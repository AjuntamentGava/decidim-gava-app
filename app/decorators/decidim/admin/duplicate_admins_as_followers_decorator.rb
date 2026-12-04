# frozen_string_literal: true

module Decidim
  module Admin
    # Decidim makes the organization admins follow a space when it is created or
    # imported, but not when it is duplicated. This decorator covers that case.
    module DuplicateAdminsAsFollowersDecorator
      def self.decorate
        Decidim::Assemblies::Admin::DuplicateAssembly.prepend(
          Module.new do
            include Decidim::Admin::DuplicateAdminsAsFollowersDecorator

            private

            def duplicate_assembly(*args, **kwargs, &)
              result = super
              add_admins_as_followers_to_duplicate(@duplicated_assembly)
              result
            end
          end
        )

        Decidim::ParticipatoryProcesses::Admin::DuplicateParticipatoryProcess.prepend(
          Module.new do
            include Decidim::Admin::DuplicateAdminsAsFollowersDecorator

            private

            def duplicate_participatory_process(*args, **kwargs, &)
              result = super
              add_admins_as_followers_to_duplicate(@duplicated_process)
              result
            end
          end
        )
      end

      private

      def add_admins_as_followers_to_duplicate(space)
        return if space.blank?

        space.organization.admins.each do |admin|
          form = Decidim::FollowForm
                 .from_params(followable_gid: space.to_signed_global_id.to_s)
                 .with_context(
                   current_organization: space.organization,
                   current_user: admin
                 )

          Decidim::CreateFollow.new(form).call
        end
      end
    end
  end
end

Decidim::Admin::DuplicateAdminsAsFollowersDecorator.decorate
