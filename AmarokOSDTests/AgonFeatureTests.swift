import Testing
@testable import AmarokOSD

struct AgonFeatureTests {
    @Test
    func valueDomainDistinguishesNumericAndNamedFeatures() {
        #expect(TestFixtures.feature().valueDomain == .number)
        #expect(
            TestFixtures.feature(namedValues: [AgonNamedValue(name: "off", value: 0)]).valueDomain
                == .named
        )
        #expect(TestFixtures.feature(supportPath: .capabilityList).valueDomain == .named)
        #expect(TestFixtures.feature(supportPath: .maximum).valueDomain == .named)
    }

    @Test
    func numericWriteValidation() {
        let feature = TestFixtures.feature()
        let value = TestFixtures.value(maximum: 100)

        #expect(feature.numericMaximum(for: value) == 100)
        #expect(feature.canWrite(0, for: value))
        #expect(feature.canWrite(100, for: value))
        #expect(!feature.canWrite(101, for: value))
        #expect(feature.hasAdjustableValues(for: value))

        let fixedValue = TestFixtures.value(maximum: 0)
        #expect(!feature.canWrite(0, for: fixedValue))
        #expect(!feature.hasAdjustableValues(for: fixedValue))
    }

    @Test
    func capabilityValuesPreserveOrderDeduplicateAndProvideFallbacks() {
        let namedValues = [
            AgonNamedValue(name: "off", value: 0),
            AgonNamedValue(name: "on", value: 1)
        ]
        let feature = TestFixtures.feature(namedValues: namedValues, supportPath: .capabilityList)
        let value = TestFixtures.value(capabilities: [1, 1, 2, 0])
        let expected = [
            namedValues[1],
            AgonNamedValue(name: "2", value: 2),
            namedValues[0]
        ]

        #expect(feature.availableNamedValues(for: value) == expected)
        #expect(feature.renderStrategy(for: value) == .capabilityList(expected))
    }

    @Test
    func maximumAndStaticNamedValuesUseExpectedSources() {
        let metadata = [
            AgonNamedValue(name: "off", value: 0),
            AgonNamedValue(name: "on", value: 1)
        ]
        let runtimeValues = [AgonNamedValue(name: "custom", value: 2)]
        let value = TestFixtures.value(namedValues: runtimeValues)

        let maximumFeature = TestFixtures.feature(namedValues: metadata, supportPath: .maximum)
        #expect(maximumFeature.availableNamedValues(for: value) == runtimeValues)
        #expect(maximumFeature.renderStrategy(for: value) == .maximum(runtimeValues))

        let staticFeature = TestFixtures.feature(namedValues: metadata)
        #expect(staticFeature.availableNamedValues(for: value) == metadata)
        #expect(staticFeature.renderStrategy(for: value) == .staticNamed(metadata))
    }

    @Test
    func namedWriteValidationOnlyAcceptsAvailableValues() {
        let feature = TestFixtures.feature(
            namedValues: [
                AgonNamedValue(name: "off", value: 0),
                AgonNamedValue(name: "on", value: 1)
            ]
        )
        let value = TestFixtures.value(current: 0, maximum: 1)

        #expect(feature.canWrite(1, for: value))
        #expect(!feature.canWrite(2, for: value))
        #expect(feature.hasAdjustableValues(for: value))
        #expect(feature.numericMaximum(for: value) == nil)
    }

    @Test
    func namedFeatureWithoutValuesIsNotAdjustable() {
        let feature = TestFixtures.feature(supportPath: .maximum)
        #expect(!feature.hasAdjustableValues(for: TestFixtures.value()))
    }

    @Test
    func displayTextUsesNamedBooleanAndNumericRepresentations() {
        let namedFeature = TestFixtures.feature(
            namedValues: [AgonNamedValue(name: "off", value: 0)]
        )
        #expect(namedFeature.valueDomain == .named)
        #expect(TestFixtures.value(current: 0).displayText(for: namedFeature) == "关闭")

        let booleanFeature = TestFixtures.feature()
        #expect(TestFixtures.value(current: 1, maximum: 1).displayText(for: booleanFeature) == "开启")
        #expect(TestFixtures.value(current: 0, maximum: 1).displayText(for: booleanFeature) == "关闭")
        #expect(TestFixtures.value(current: 2, maximum: 1).displayText(for: booleanFeature) == "2")
        #expect(TestFixtures.value(current: 25).displayText(for: booleanFeature) == "25")
    }

    @Test
    func displayTextPrefersRuntimeNamedMetadata() {
        let feature = TestFixtures.feature(
            namedValues: [AgonNamedValue(name: "on", value: 1)]
        )
        let value = TestFixtures.value(
            current: 1,
            namedValues: [AgonNamedValue(name: "custom", value: 1)]
        )

        #expect(value.displayText(for: feature) == "Custom")
    }

    @Test
    func dialPointIsDisabledWhenMaximumIsZero() {
        let switchValues = [
            AgonNamedValue(name: "off", value: 0),
            AgonNamedValue(name: "on", value: 1)
        ]
        let dialPoint = TestFixtures.feature(name: "dial-point", namedValues: switchValues)

        let disabledValue = TestFixtures.value(current: 0, maximum: 0)
        #expect(dialPoint.availableNamedValues(for: disabledValue) == [])
        #expect(!dialPoint.hasAdjustableValues(for: disabledValue))
        #expect(!dialPoint.canWrite(1, for: disabledValue))

        let enabledValue = TestFixtures.value(current: 0, maximum: 2)
        #expect(dialPoint.availableNamedValues(for: enabledValue) == switchValues)
        #expect(dialPoint.hasAdjustableValues(for: enabledValue))
        #expect(dialPoint.canWrite(1, for: enabledValue))
    }

    @Test
    func unmatchedValueMessageIncludesKnownPresetNameWhenAvailable() {
        let inputSource = TestFixtures.feature(
            name: "input-source",
            namedValues: [
                AgonNamedValue(name: "dp1", value: 15),
                AgonNamedValue(name: "dp2", value: 16),
                AgonNamedValue(name: "hdmi1", value: 17),
                AgonNamedValue(name: "usb-c1", value: 21)
            ],
            supportPath: .capabilityList
        )
        let availableValues = [
            AgonNamedValue(name: "dp1", value: 15),
            AgonNamedValue(name: "hdmi1", value: 17),
            AgonNamedValue(name: "usb-c1", value: 21)
        ]

        let matched = TestFixtures.value(current: 21, capabilities: [15, 17, 21])
        #expect(matched.unmatchedValueMessage(for: inputSource, availableValues: availableValues) == nil)

        let knownOutsideList = TestFixtures.value(current: 16, capabilities: [15, 17, 21])
        #expect(
            knownOutsideList.unmatchedValueMessage(for: inputSource, availableValues: availableValues)
                == "当前值：DP 2（16），未在显示器上报的可选列表中。"
        )

        let unknownOutsideList = TestFixtures.value(current: 99, capabilities: [15, 17, 21])
        #expect(
            unknownOutsideList.unmatchedValueMessage(for: inputSource, availableValues: availableValues)
                == "当前值（99）未在显示器上报的可选列表中。"
        )
    }

    @Test
    func writeConfirmationIsLimitedToRiskyFeatures() {
        #expect(TestFixtures.feature(name: "input-source").requiresWriteConfirmation)
        #expect(TestFixtures.feature(name: "pixel-orbiting").requiresWriteConfirmation)
        #expect(TestFixtures.feature(name: "thermal-protection").requiresWriteConfirmation)
        #expect(!TestFixtures.feature(name: "brightness").requiresWriteConfirmation)
    }

    @Test
    func autoWarningAndPixelRefreshBelongToPanelCareCategory() {
        #expect(TestFixtures.feature(name: "auto-warning").category == .panelCare)

        let pixelRefresh = AgonAction(name: "pixel-refresh", address: "e2:a0:36", value: 1)
        #expect(pixelRefresh.category == .panelCare)
        #expect(pixelRefresh.title == "像素刷新")
        #expect(pixelRefresh.requiresConfirmation)
    }
}
