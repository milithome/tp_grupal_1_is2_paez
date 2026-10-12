Sequel.migration do
  up do
    alter_table(:job_offers) do
      add_column :exp_years, Integer
    end
  end

  down do
    alter_table(:job_offers) do
      drop_column :exp_years
    end
  end
end
