import XCTest
@testable import Domain

/// 1인 가구 (본인 기본공제 + 4대보험 특별소득공제 + 근로소득세액공제) at different salaries.
/// Source: 알셈 「연봉별 연말정산 예상 (2026년 귀속)」 https://alsem.co.kr/yearend/salary/ (2026-10-30),
/// which lists 총급여, 과세표준 and 결정세액+지방소득세. The 4대보험 amount is backed out from its 과세표준.
/// Covers the 24%·35% brackets and every 근로소득세액공제 한도 segment, which the 6,000만원 홈택스 case doesn't.
final class SalarySweepGoldenTests: XCTestCase {
    let calculator = YearEndTaxCalculator(rules: .year2026)

    private func totalTax(salary: Int, taxBase: Int) -> TaxResult {
        let rules = calculator.rules
        let earnedIncome = salary - min(rules.earnedIncomeDeduction.apply(to: salary), rules.earnedIncomeDeductionCap)
        var p = TaxProfile()
        p.salary = salary
        p.healthInsurance = earnedIncome - rules.personal.basic - taxBase
        let result = calculator.calculate(p)
        XCTAssertEqual(result.taxBase, taxBase)
        return result
    }

    func testSalarySweep() {
        let cases: [(salary: Int, taxBase: Int, total: Int)] = [
            (32_600_000, 17_792_600, 735_779),
            (37_600_000, 21_556_600, 1_397_319),
            (47_600_000, 29_345_080, 2_729_938),
            (57_600_000, 37_872_840, 4_137_018),
            (67_600_000, 46_401_440, 5_544_237),
            (77_600_000, 54_929_920, 7_615_498),
            (97_600_000, 72_865_640, 12_350_528),
            // 알셈 shows 17,655,060. By hand: 3,400,160 × 35% = 1,190,056 exactly, so 결정세액 16,050,056 + 지방소득세 1,605,005.
            (117_600_000, 91_400_160, 17_655_061),
        ]
        for c in cases {
            let result = totalTax(salary: c.salary, taxBase: c.taxBase)
            XCTAssertEqual(result.determinedTax + result.localTax, c.total, "총급여 \(c.salary)")
            XCTAssertFalse(result.usedStandardCredit, "총급여 \(c.salary)")
        }
    }
}
