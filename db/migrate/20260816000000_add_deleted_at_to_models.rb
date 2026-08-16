class AddDeletedAtToModels < ActiveRecord::Migration[8.0]
  def change
    add_column :monitors, :deleted_at, :datetime
    add_index :monitors, :deleted_at

    add_column :incidents, :deleted_at, :datetime
    add_index :incidents, :deleted_at

    add_column :status_pages, :deleted_at, :datetime
    add_index :status_pages, :deleted_at

    add_column :status_page_components, :deleted_at, :datetime
    add_index :status_page_components, :deleted_at

    add_column :on_call_schedules, :deleted_at, :datetime
    add_index :on_call_schedules, :deleted_at

    add_column :team_memberships, :deleted_at, :datetime
    add_index :team_memberships, :deleted_at

    add_column :api_keys, :deleted_at, :datetime
    add_index :api_keys, :deleted_at
  end
end
