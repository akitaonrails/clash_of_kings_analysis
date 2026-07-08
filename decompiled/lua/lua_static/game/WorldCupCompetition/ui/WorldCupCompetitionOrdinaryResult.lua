local WorldCupCompetitionOrdinaryResult = class("WorldCupCompetitionOrdinaryResult", PopupBaseView)

local TAG_RICH_DES = 53171812
local TAG_RICH_PCT = 53171845

--- IFHyperlinkText：<c aarrggbb>，与本工程 BlogView 等用法一致
local COLOR_DES_BASE = "fbebbbff"
local COLOR_DES_PARAM = "ffffffff"
local COLOR_PCT_BASE = "b69e77ff"
local COLOR_DES_FAIL = "767676ff"
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
function WorldCupCompetitionOrdinaryResult:create(data)
    local view = WorldCupCompetitionOrdinaryResult.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionOrdinaryResult_ui"):create(view, 1)
    view:initView(data)
    return view
end

function WorldCupCompetitionOrdinaryResult:initView(data)
    self.m_resultData = data or {}
    self.m_curResultIdx = 1
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pYesBtn, getLang("623484"))

    if #self.m_resultData > 0 then
        self:showResultAtIndex(1)
    else
        self:refreshResultNavButtons()
    end
end



function WorldCupCompetitionOrdinaryResult:applyChampionDisplay(info)
  
    local code =  WorldCupCompetitionCtl:getInstance():getNameByCode(info.tag) 
    --local name = code and getLang(code.nameid) or ""
    local name = tostring(info.tag or "")
    local nameRich = "<c " .. COLOR_DES_PARAM .. ">" .. name .. "<c " .. COLOR_DES_BASE .. ">"
    local desRich = "<s 22><c " .. COLOR_DES_BASE .. ">" .. getLang4Lua("53171830", nameRich)
    if tonumber(info.m) <= 0 then
        nameRich = "<c " .. COLOR_DES_FAIL .. ">" .. name .. "<c " .. COLOR_DES_FAIL .. ">"
        desRich = "<s 22><c " .. COLOR_DES_FAIL .. ">" .. getLang4Lua("53171831", nameRich)
    end
    if self.ui.m_desLab and not tolua.isnull(self.ui.m_desLab) then
        replaceRichText(self.ui.m_desLab, desRich, TAG_RICH_DES, true, false)
    end
    self.ui.m_winBg:setVisible(tonumber(info.m) > 0)
    self.ui.m_loseBg:setVisible(true)

    local gu = tonumber(info.gu) or 0
    local total = tonumber(info.total) or 0
    local pct = 0
    if total > 0 then
        pct = math.floor(gu * 100 / total + 0.5)
    end
    local pctStr = pct .. "%"
    local fail_str = tonumber(info.m) <= 0 and "53171844" or "53171845"
    local pctRich = "<c " .. COLOR_DES_BASE .. ">" .. pctStr .. "<c " .. COLOR_PCT_BASE .. ">"
    local lineRich = "<c " .. COLOR_PCT_BASE .. ">" .. getLang4Lua(fail_str, pctRich)
    if self.ui.m_pLabelTTF21 and not tolua.isnull(self.ui.m_pLabelTTF21) then
        replaceRichText(self.ui.m_pLabelTTF21, lineRich, TAG_RICH_PCT, true, false)
    end
    self.ui.m_iconNumLabel:setString(info.m)

    self.ui.m_victoryNode:setVisible(tonumber(info.m) > 0)
    self.ui.m_failNode:setVisible(tonumber(info.m) <= 0)
end

function WorldCupCompetitionOrdinaryResult:refreshResultNavButtons()
    local n = #(self.m_resultData or {})
    local idx = self.m_curResultIdx or 1
    local left = self.ui.m_leftNode
    local right = self.ui.m_rightNode
    if n <= 1 then
        if left and not tolua.isnull(left) then
            left:setVisible(false)
        end
        if right and not tolua.isnull(right) then
            right:setVisible(false)
        end
        return
    end
    if left and not tolua.isnull(left) then
        left:setVisible(idx > 1)
    end
    if right and not tolua.isnull(right) then
        right:setVisible(idx < n)
    end
end

function WorldCupCompetitionOrdinaryResult:showResultAtIndex(idx)
    local data = self.m_resultData or {}
    if idx < 1 or idx > #data then
        return
    end
    self.m_curResultIdx = idx
    self:applyChampionDisplay(data[idx])
    self:refreshResultNavButtons()
end

function WorldCupCompetitionOrdinaryResult:onLeftClick()
    local idx = self.m_curResultIdx or 1
    if idx <= 1 then
        return
    end
    self:showResultAtIndex(idx - 1)
end

function WorldCupCompetitionOrdinaryResult:onRightClick()
    local idx = self.m_curResultIdx or 1
    local n = #(self.m_resultData or {})
    if idx >= n then
        return
    end
    self:showResultAtIndex(idx + 1)
end

function WorldCupCompetitionOrdinaryResult:onEnter()
    --gNotifierCenter:listen("fifa2026WorldCupGuess.showMatchResults", self.onMatchResults, self)
end

function WorldCupCompetitionOrdinaryResult:onExit()
    --gNotifierCenter:ignore("fifa2026WorldCupGuess.showMatchResults", self.onMatchResults, self)
end



function WorldCupCompetitionOrdinaryResult:onConfirm()

    self:call("closeSelf")
end

function WorldCupCompetitionOrdinaryResult:onCancel()

    self:call("closeSelf")
end

return WorldCupCompetitionOrdinaryResult
