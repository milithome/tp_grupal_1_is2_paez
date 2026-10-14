Sequel.migration do
  up do
    add_column :job_offers, :is_completed, TrueClass, default: false
  end

  down do
    drop_column :job_offers, :is_completed
  end
end
