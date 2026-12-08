// agent/internal/api/client.go
package api

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/config"
)

// Client wraps HTTP communication with The Last Deploy backend API,
// automatically attaching Bearer auth and active workspace headers.
type Client struct {
	BaseURL string
	Token   string
	OrgSlug string
	HTTP    *http.Client
}

// NewClient builds an API client from the loaded CLI configuration.
func NewClient(cfg *config.Config, timeout time.Duration) *Client {
	if cfg == nil {
		return NewRawClient("", "", "", timeout)
	}
	return NewRawClient(cfg.APIBaseURL, cfg.AuthToken, cfg.ActiveOrgSlug(), timeout)
}

// NewRawClient builds an API client from explicit connection parameters.
func NewRawClient(baseURL, token, orgSlug string, timeout time.Duration) *Client {
	if timeout <= 0 {
		timeout = 15 * time.Second
	}
	return &Client{
		BaseURL: strings.TrimRight(baseURL, "/"),
		Token:   token,
		OrgSlug: strings.TrimSpace(orgSlug),
		HTTP:    &http.Client{Timeout: timeout},
	}
}

// NewRequest creates an http.Request with Authorization and workspace headers pre-populated.
func (c *Client) NewRequest(method, endpoint string, body io.Reader) (*http.Request, error) {
	url := endpoint
	if !strings.HasPrefix(endpoint, "http://") && !strings.HasPrefix(endpoint, "https://") {
		if !strings.HasPrefix(endpoint, "/") {
			endpoint = "/" + endpoint
		}
		url = c.BaseURL + endpoint
	}
	req, err := http.NewRequest(method, url, body)
	if err != nil {
		return nil, err
	}
	if c.Token != "" {
		req.Header.Set("Authorization", "Bearer "+c.Token)
	}
	if c.OrgSlug != "" {
		req.Header.Set("X-Organization-Slug", c.OrgSlug)
		req.Header.Set("X-Organization", c.OrgSlug)
	}
	return req, nil
}

// Do executes a pre-built request using the client's HTTP transport.
func (c *Client) Do(req *http.Request) (*http.Response, error) {
	return c.HTTP.Do(req)
}

// GetJSON performs a GET request and optionally decodes JSON into out.
// It returns the HTTP status code, raw response bytes, and any transport/decode error.
func (c *Client) GetJSON(endpoint string, out any) (int, []byte, error) {
	req, err := c.NewRequest(http.MethodGet, endpoint, nil)
	if err != nil {
		return 0, nil, err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := c.HTTP.Do(req)
	if err != nil {
		return 0, nil, err
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return resp.StatusCode, nil, err
	}
	if out != nil && resp.StatusCode >= 200 && resp.StatusCode < 300 {
		if err := json.Unmarshal(body, out); err != nil {
			return resp.StatusCode, body, err
		}
	}
	return resp.StatusCode, body, nil
}

// PostJSON sends a JSON POST request and returns (error, shouldRetry, decodedBody).
func (c *Client) PostJSON(endpoint string, payload any) (error, bool, map[string]interface{}) {
	var bodyReader io.Reader
	if payload != nil {
		data, err := json.Marshal(payload)
		if err != nil {
			return err, false, nil
		}
		bodyReader = bytes.NewReader(data)
	}

	req, err := c.NewRequest(http.MethodPost, endpoint, bodyReader)
	if err != nil {
		return err, false, nil
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := c.HTTP.Do(req)
	if err != nil {
		return err, true, nil
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK && resp.StatusCode != http.StatusCreated {
		body, _ := io.ReadAll(resp.Body)
		retry := resp.StatusCode >= 500 || resp.StatusCode == http.StatusRequestTimeout || resp.StatusCode == http.StatusTooManyRequests
		return fmt.Errorf("API returned %d: %s", resp.StatusCode, strings.TrimSpace(string(body))), retry, nil
	}

	var respBody map[string]interface{}
	_ = json.NewDecoder(resp.Body).Decode(&respBody)
	return nil, false, respBody
}

