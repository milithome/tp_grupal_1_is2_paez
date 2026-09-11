Sequel.migration do
  up do
    create_table(:job_applications) do
      primary_key :id
      String :applicant_name
      String :applicant_surname
      String :applicant_birthdate
      String :applicant_email
      Integer :job_offer_id
      Date :created_on
      Date :updated_on

      index %i[job_offer_id applicant_email], unique: true
    end
  end

  down do
    drop_table(:job_applications)
  end
end
