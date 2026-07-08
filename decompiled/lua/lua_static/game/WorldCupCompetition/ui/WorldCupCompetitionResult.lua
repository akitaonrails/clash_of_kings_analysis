local WorldCupCompetitionResult = class("WorldCupCompetitionResult", PopupBaseView)
local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local TAG_RICH_DES = 53171812
local TAG_RICH_PCT = 53171845

--- IFHyperlinkText：<c aarrggbb>，与本工程 BlogView 等用法一致
local COLOR_DES_BASE = "fbebbbff"
local COLOR_DES_PARAM = "ffffffff"
local COLOR_PCT_BASE = "b69e77ff"
local COLOR_DES_FAIL = "767676ff"

function WorldCupCompetitionResult:create(data)
    local view = WorldCupCompetitionResult.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionResult_ui"):create(view, 1)
    view:initView(data)
    return view
end

function WorldCupCompetitionResult:initView(data)
    self.m_resultData = data or {}

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pYesBtn, getLang("623484"))
    self:applyChampionDisplay(data)
end



function WorldCupCompetitionResult:applyChampionDisplay(info)
  
    local code =  WorldCupCompetitionCtl:getInstance():getNameByCode(info.name) 
    local name = code and getLang(code.nameid) or ""
    local nameRich = "<c " .. COLOR_DES_PARAM .. ">" .. name .. "<c " .. COLOR_DES_BASE .. ">"
    local desRich = "<s 22><c " .. COLOR_DES_BASE .. ">" .. getLang4Lua("53171812", nameRich)

    if tonumber(info.m) <= 0 then
        nameRich = "<c " .. COLOR_DES_FAIL .. ">" .. name .. "<c " .. COLOR_DES_FAIL .. ">"
        desRich = "<s 22><c " .. COLOR_DES_FAIL .. ">" .. getLang4Lua("53171813", nameRich)
    end
    if self.ui.m_desLab and not tolua.isnull(self.ui.m_desLab) then
        replaceRichText(self.ui.m_desLab, desRich, TAG_RICH_DES, true, false)
    end
    --self.ui.m_winBg:setVisible(tonumber(info.m) > 0)
    --self.ui.m_loseBg:setVisible(tonumber(info.m) < 0)
    
    local gu = tonumber(info.gu) or 0
    local total = tonumber(info.total) or 0
    local pct = 0
    if total > 0 then
        pct = math.floor(gu * 100 / total + 0.5)
    end
    local pctStr = pct .. "%"
    local pctRich = "<s 18><c " .. COLOR_DES_BASE .. ">" .. pctStr .. "<c " .. COLOR_PCT_BASE .. ">"
    local lineRich = "<c " .. COLOR_PCT_BASE .. ">" .. getLang4Lua("53171845", pctRich)
    if tonumber(info.m) <= 0 then 
        lineRich = "<c " .. COLOR_PCT_BASE .. ">" .. getLang4Lua("53171844", pctRich)
    end
    if self.ui.m_pLabelTTF21 and not tolua.isnull(self.ui.m_pLabelTTF21) then
        replaceRichText(self.ui.m_pLabelTTF21, lineRich, TAG_RICH_PCT, true, false)

    --     local contentLabel = IFHyperlinkText:call("create",lineRich,cc.size(450,40), false, false)
 
    --    -- contentLabel = cc.Label:create()
    --     contentLabel:setAnchorPoint(cc.p(0, 0))
    --     --contentLabel:setSystemFontSize(18)
    --     --contentLabel:setColor(params.color or cc.c3b(255, 255, 255))
    --     --contentLabel:setString(params.text) --‘永久’
    --     contentLabel:setPositionY(0)
    --     --contentLabel:setDimensions(450, 0)
    --     self.ui.m_pLabelTTF21:addChild(contentLabel)
    end
    self.ui.m_iconNumLabel:setString(info.m)

    self.ui.m_victoryNode:setVisible(tonumber(info.m) > 0)
    self.ui.m_failNode:setVisible(tonumber(info.m) <= 0)
   
    local code = WorldCupCompetitionCtl:getInstance().getTeamFlagFrameName(info.name)
	local sf = CCLoadSprite:call("getSF",(code or "")..".png")
	if sf then 
        self.ui.m_nationIcon:setSpriteFrame(sf)
    end
end

function WorldCupCompetitionResult:refreshResultNavButtons()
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

function WorldCupCompetitionResult:onEnter()
    --gNotifierCenter:listen("fifa2026WorldCupGuess.showMatchResults", self.onMatchResults, self)
end

function WorldCupCompetitionResult:onExit()
    --gNotifierCenter:ignore("fifa2026WorldCupGuess.showMatchResults", self.onMatchResults, self)
end



function WorldCupCompetitionResult:onConfirm()

    self:call("closeSelf")
end

function WorldCupCompetitionResult:onCancel()

    self:call("closeSelf")
end

return WorldCupCompetitionResult
