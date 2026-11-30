Redmine::Plugin.register :redmine_merge_request_links do
  name 'Redmine Merge Request Links'
  author 'Tim Fischbach'
  description 'Display links to Gitlab merge requests and GitHub pull requests'
  version '2.3.0'
  url 'https://github.com/tf/redmine_merge_request_links'
  author_url 'https://github.com/tf'

  requires_redmine version_or_higher: '6.0'

  project_module :merge_request_links do
    permission :view_associated_merge_requests, {}
  end
end

# Redmine >= 6 runs this file in a to_prepare block with lib/ managed by
# Zeitwerk, so patches are applied here instead of when their files load.
unless Issue.included_modules.include?(RedmineMergeRequestLinks::Patches::IssuePatch)
  Issue.include(RedmineMergeRequestLinks::Patches::IssuePatch)
end

# Prepended, not alias_method chains: other plugins (redmine_checklists)
# prepend the same methods.
{
  IssueQuery => RedmineMergeRequestLinks::Patches::IssueQueryPatch,
  QueriesHelper => RedmineMergeRequestLinks::Patches::QueriesHelperPatch
}.each do |target, patch|
  target.prepend(patch) unless target.ancestors.include?(patch)
end

# Registers the hook listener (on class definition).
RedmineMergeRequestLinks::Hooks
