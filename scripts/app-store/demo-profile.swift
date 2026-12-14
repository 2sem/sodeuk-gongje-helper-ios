// Prints the demo TaxProfile used for App Store screenshots as JSON.
// Built together with Sources/Domain/Entities/TaxProfile.swift by capture-screenshots.sh.
import Foundation

@main
enum DemoProfile {
    static func main() throws {
        var profile = TaxProfile()
        profile.salary = 55_000_000
        profile.prepaidTaxSource = .estimate
        profile.isMarried = true
        profile.spouseSalary = 38_000_000
        profile.children = [ChildInfo(name: "첫째", birthYear: 2019, schoolLevel: .school, educationExpense: 1_200_000)]
        profile.dependents = [DependentInfo(relation: .parent, age: 68, otherClaimantSalary: 42_000_000, medicalExpense: 1_200_000)]
        profile.nationalPension = 2_475_000
        profile.healthInsurance = 1_950_000
        profile.employmentInsurance = 495_000
        profile.card.credit = 14_500_000
        profile.card.debit = 3_200_000
        profile.card.transit = 600_000
        profile.subscriptionSavings = 1_200_000
        profile.pensionSavings = 3_000_000
        profile.insurancePremium = 800_000
        profile.medicalGeneral = 900_000

        let encoder = JSONEncoder()
        FileHandle.standardOutput.write(try encoder.encode(profile))
    }
}
