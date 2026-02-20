*** Settings ***
Library    Browser
Library    OperatingSystem

*** Variables ***
${BS_PROJECT}    Robot Browser Workshop
${BS_BUILD}      RF BrowserStack
${BS_OS}         Windows
${BS_OS_VER}     11
${BS_BROWSER}    chrome
${BS_BROWSER_VER}    latest

*** Keywords ***
Open Playwright Site
    New Browser    chromium    headless=${False}
    New Context    viewport={'width': 1920, 'height': 1080}
    New Page    url=https://playwright.dev/

Normalize Text
    [Arguments]    ${text}
    # Poistaa yleisimmät näkymättömät ja typografiset merkit:
    # - zero width space (U+200B)
    # - zero width non-joiner (U+200C)
    # - zero width joiner (U+200D)
    # - BOM (U+FEFF)
    # - non-breaking space (U+00A0)
    ${normalized}=    Evaluate
    ...    __import__('re').sub(r'[\u200B\u200C\u200D\uFEFF\u00A0]', '', '''${text}''').strip()
    RETURN    ${normalized}

Go To The Page And Verify Header
    [Arguments]    ${url}    ${expected_header}
    Go To    ${url}
    Wait For Load State    load    timeout=10000
    ${actual_header}=    Get Text    h1
    ${actual_header}=    Normalize Text    ${actual_header}
    Should Be Equal As Strings    ${actual_header}    ${expected_header}

Verify Navbar Dropdown Items
    Hover    css=.navbar__item.dropdown.dropdown--hoverable
    Wait For Elements State    css=.dropdown__menu    visible    5s

    Wait For Elements State    role=link[name="Node.js"]    visible    5s
    Wait For Elements State    css=.dropdown__menu a.dropdown__link[data-language-prefix="/python/"]    visible    5s
    Wait For Elements State    css=.dropdown__menu a.dropdown__link[data-language-prefix="/java/"]    visible    5s
    Wait For Elements State    css=.dropdown__menu a.dropdown__link[data-language-prefix="/dotnet/"]    visible    5s

Open Playwright Site on BrowserStack
    # Luetaan tunnukset ENV:stä
    ${bs_user}=    Get Environment Variable    BROWSERSTACK_USERNAME
    ${bs_key}=     Get Environment Variable    BROWSERSTACK_ACCESS_KEY
    Run Keyword If    '${bs_user}' == '' or '${bs_key}' == ''    Fail
    ...    Missing BrowserStack creds. Set BROWSERSTACK_USERNAME and BROWSERSTACK_ACCESS_KEY.

    # Rakennetaan caps (BrowserStack Playwright -capabilities)
    &{caps}=    Create Dictionary
    ...    os=${BS_OS}
    ...    os_version=${BS_OS_VER}
    ...    browser=${BS_BROWSER}
    ...    browser_version=${BS_BROWSER_VER}
    ...    project=${BS_PROJECT}
    ...    build=${BS_BUILD}
    ...    name=${SUITE NAME}
    ...    browserstack.username=${bs_user}
    ...    browserstack.accessKey=${bs_key}

    # Encode caps -> wsEndpoint ja yhdistä BrowserStackiin
    ${bs_encoded_caps}=    Evaluate    urllib.parse.quote(json.dumps($caps))    modules=json,urllib.parse
    Connect To Browser     wss://cdp.browserstack.com/playwright?caps=${bs_encoded_caps}

    # Tee normaali Browser-kirjaston konteksti & sivu
    New Context
    New Page    https://playwright.dev/