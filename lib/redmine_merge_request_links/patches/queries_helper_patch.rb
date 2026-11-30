module RedmineMergeRequestLinks
  module Patches
    # Prepended to QueriesHelper (alias_method chains break other plugins
    # that prepend column_value, e.g. redmine_checklists).
    module QueriesHelperPatch
      def column_value(column, item, value)
        if column.name == :merge_requests
          if User.current.allowed_to?(:view_associated_merge_requests, item.project)
            render :partial => 'merge_request_links/column', :locals => { :merge_requests => value }
          else
            ''
          end
        else
          super
        end
      end
    end
  end
end
