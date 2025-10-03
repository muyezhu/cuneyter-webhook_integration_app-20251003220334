require 'rails_helper'

RSpec.describe "Registrations with Validations", type: :request do
  describe "POST /registration" do
    context "with valid parameters" do
      it "creates a new user and signs them in" do
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "newuser@example.com",
              password: "password123",
              password_confirmation: "password123"
            }
          }
        }.to change(User, :count).by(1)
        
        expect(response).to redirect_to(root_path)
        follow_redirect!
        expect(response.body).to include("Successfully signed up!")
      end
    end

    context "with invalid email" do
      it "does not create a user and shows error for blank email" do
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "",
              password: "password123",
              password_confirmation: "password123"
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Email address can&#39;t be blank")
      end

      it "does not create a user and shows error for invalid email format" do
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "invalid-email",
              password: "password123",
              password_confirmation: "password123"
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Email address must be a valid email address")
      end

      it "does not create a user and shows error for duplicate email" do
        existing_user = create(:user, email_address: "existing@example.com")
        
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "EXISTING@EXAMPLE.COM", # Test case insensitivity
              password: "password123",
              password_confirmation: "password123"
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Email address has already been taken")
      end
    end

    context "with invalid password" do
      it "does not create a user and shows error for short password" do
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "newuser@example.com",
              password: "short",
              password_confirmation: "short"
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Password must be at least 8 characters")
      end

      it "does not create a user and shows error for password too long" do
        long_password = "a" * 73
        
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "newuser@example.com",
              password: long_password,
              password_confirmation: long_password
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Password must be at most 72 characters")
      end

      it "does not create a user and shows error for password mismatch" do
        expect {
          post registration_path, params: { 
            user: { 
              email_address: "newuser@example.com",
              password: "password123",
              password_confirmation: "different123"
            }
          }
        }.not_to change(User, :count)
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Password confirmation doesn&#39;t match Password")
      end
    end
  end

  describe "GET /registration/new" do
    it "renders the registration form" do
      get new_registration_path
      
      expect(response).to be_successful
      expect(response.body).to include("Sign up")
      expect(response.body).to include("Email address")
      expect(response.body).to include("Password")
      expect(response.body).to include("Confirm password")
    end
  end
end