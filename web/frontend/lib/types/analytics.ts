export interface AnalyticsOverviewResponse {
  organization_id: number;
  organization_slug: string;
  organization_name: string;
  total_members: number;
  total_learners: number;
  total_cohorts: number;
  total_learning_paths: number;
  total_modules_available: number;
  total_verified_modules: number;
  total_unverified_modules: number;
  total_completed_labs: number;
  total_completed_sections: number;
  total_verified_xp: number;
  total_unverified_xp: number;
  learners_started: number;
  learners_completed_lab: number;
  learners_not_started: number;
  learners_completed_module?: number;
  dau?: number;
  wau?: number;
  mau?: number;
  stickiness_pct?: number;
  active_learners_in_period?: number;
  inactive_learners_14d?: number;
  lab_completions_in_period?: number;
  lab_completions_delta_pct?: number | null;
  new_learners_in_period?: number;
  new_learners_delta_pct?: number | null;
  xp_earned_in_period?: number;
  xp_earned_delta_pct?: number | null;
}

export interface ActivityTrendPoint {
  date: string;
  count: number;
}

export interface XpTrendPoint {
  date: string;
  xp: number;
}

export interface AnalyticsTrendsResponse {
  period: string;
  start_date?: string | null;
  end_date?: string | null;
  lab_completions: ActivityTrendPoint[];
  section_completions: ActivityTrendPoint[];
  xp_earned: XpTrendPoint[];
  new_members: ActivityTrendPoint[];
  new_learners: ActivityTrendPoint[];
  active_learners?: ActivityTrendPoint[];
}

export interface CohortAnalyticsItem {
  cohort_id: number;
  name: string;
  status: string;
  starts_at?: string | null;
  ends_at?: string | null;
  member_count: number;
  learners_started: number;
  completed_labs: number;
  completed_sections: number;
  total_verified_xp: number;
  total_unverified_xp: number;
}

export interface CohortLearnerProgressItem {
  user_id: number;
  username: string;
  email: string;
  joined_at?: string | null;
  completed_labs: number;
  completed_sections: number;
  verified_xp: number;
  unverified_xp: number;
  last_active_at?: string | null;
}

export interface CohortDetailAnalyticsResponse {
  cohort: CohortAnalyticsItem;
  learners: CohortLearnerProgressItem[];
  activity_trends: ActivityTrendPoint[];
}

export interface PathAnalyticsItem {
  path_id: number;
  name: string;
  slug: string;
  visibility: string;
  status: string;
  module_count: number;
  module_ids: string[];
  learners_with_access: number;
  learners_with_progress: number;
  completed_labs: number;
}

export interface PathModuleDetailItem {
  module_id: string;
  title: string;
  status: string;
  total_labs: number;
  total_sections: number;
  completed_labs: number;
}

export interface PathDetailAnalyticsResponse {
  path: PathAnalyticsItem;
  modules: PathModuleDetailItem[];
}

export interface ContentItemMetric {
  id: string;
  title: string;
  status: string;
  owner_organization_id?: number | null;
  is_tld_owned: boolean;
  completions_count: number;
  distinct_learners_count: number;
  total_labs?: number;
  completion_rate_pct?: number;
}

export interface TopicMetric {
  topic: string;
  modules_count: number;
  completions_count: number;
  distinct_learners_count: number;
}

export interface DifficultyMetric {
  difficulty: string;
  modules_count: number;
  completions_count: number;
  distinct_learners_count: number;
}

export interface ContentAnalyticsResponse {
  most_completed_modules: ContentItemMetric[];
  most_completed_sections: ContentItemMetric[];
  most_completed_labs: ContentItemMetric[];
  least_completed_modules: ContentItemMetric[];
  verified_modules_count: number;
  unverified_modules_count: number;
  verified_lab_completions: number;
  unverified_lab_completions: number;
  tld_owned_modules_count: number;
  org_owned_modules_count: number;
  by_topic?: TopicMetric[];
  by_difficulty?: DifficultyMetric[];
}

export interface XpRangeDistribution {
  range_label: string;
  learner_count: number;
}

export interface CohortXpSummary {
  cohort_id: number;
  cohort_name: string;
  verified_xp: number;
  unverified_xp: number;
}

export interface XpAnalyticsResponse {
  total_verified_xp: number;
  total_unverified_xp: number;
  average_xp: number;
  median_xp: number;
  max_xp: number;
  min_xp: number;
  distribution: XpRangeDistribution[];
  cohort_xp: CohortXpSummary[];
}

export interface LearnerAnalyticsItem {
  user_id: number;
  username: string;
  email: string;
  membership_id: number;
  role: string;
  joined_at?: string | null;
  total_xp: number;
  verified_xp: number;
  unverified_xp: number;
  completed_labs_count: number;
  completed_sections_count: number;
  last_active_at?: string | null;
  cohorts: string[];
}

export interface LearnerCompletedLabItem {
  lab_id: string;
  title: string;
  module_id?: string | null;
  module_title?: string | null;
  xp_awarded: number;
  completed_at: string;
}

export interface LearnerCompletedSectionItem {
  section_id: string;
  title: string;
  module_id?: string | null;
  xp_awarded: number;
  completed_at: string;
}

export interface LearnerModuleProgressItem {
  module_id: string;
  title: string;
  status: string;
  completed_labs: number;
  total_labs: number;
  completed_sections: number;
  total_sections: number;
  percent_complete: number;
}

export interface LearnerDetailAnalyticsResponse {
  learner: LearnerAnalyticsItem;
  completed_labs: LearnerCompletedLabItem[];
  completed_sections: LearnerCompletedSectionItem[];
  module_progress: LearnerModuleProgressItem[];
}
