package doctor

import (
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestRegistry(t *testing.T) {
	for code, want := range map[int]checkStatus{200: statusOK, 401: statusOK, 503: statusWarning} {
		s := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(code) }))
		if got := checkRegistry("registry", s.URL); got.status != want {
			t.Errorf("%d: %+v", code, got)
		}
		s.Close()
	}
}
func TestDisk(t *testing.T) {
	for data, want := range map[string]checkStatus{"bad": statusWarning, "header\n/dev/a 9000000 0 5242879 0% /": statusWarning, "header\n/dev/a 9000000 0 5242880 0% /": statusOK} {
		if got := diskResult(data); got.status != want {
			t.Errorf("%q: %+v", data, got)
		}
	}
}
func TestMirror(t *testing.T) {
	for _, failure := range []string{"", "inspect", "wget", "nslookup"} {
		results := mirrorChecks(func(name string, args ...string) (string, error) {
			for _, arg := range args {
				if arg == failure {
					return "", errors.New("failed")
				}
			}
			return "172.18.0.2", nil
		})
		if (results[0].status == statusWarning) != (failure == "inspect" || failure == "wget") || (results[1].status == statusWarning) != (failure == "inspect" || failure == "nslookup") {
			t.Errorf("%q: %+v", failure, results)
		}
	}
}
