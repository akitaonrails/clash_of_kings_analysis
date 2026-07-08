local AgainistNode = class("AgainistNode", cc.Layer)

local TeamCntDialog = 
{
    ["2"] = "45000303", -- 总决赛
    ["4"] = "45000302", -- 4强赛
    ["8"] = "45000301", -- 8强赛
    ["16"] = "45000300", -- 16强赛
    ["32"] = "45000299", -- 32强赛
}
local S_MATCH_DELAY = 3

function AgainistNode:create()
    local node = AgainistNode.new()
    Drequire("game.worldCraft.match.AgainistNode_ui"):create(node, 0)
    if node:initNode() then return node end
end

function AgainistNode:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()

    local knockData = self.ctrl:getDataByKey("knock")
    local k11 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "worldCraft", "k11")

    self.matchTime = atoi(knockData.matchTime) / 1000
    self.autoMatchTime = self.matchTime + atoi(k11)
    self.captain = false
end

function AgainistNode:initNode()
    local knockData = self.ctrl:getDataByKey("knock")

    local battleSt = atoi(knockData.battleSt) / 1000
    local mark = os.date("!%a;%H;%M", battleSt)
    local slot = splitString(mark, ";")
    
    self.ui.m_weekText:setString(slot[1])
    self.ui.m_timeLabel:setString(string.join(":", slot[2], slot[3]))
    self.ui.m_teamCntText:setString(getLang(TeamCntDialog[knockData.teamCnt]))

    local now = getTimeStamp()
    
    if now >= self.autoMatchTime then
        knockData.match = "1"
    end

    local match = (knockData.match == "1")
    if match then 
        self:showAgainist() 
    else
        self.ui.m_weekText:setString("")
        self.ui.m_timeLabel:setString(getLang("170945"))
        self.ui.m_teamCntText:setString("")
    end

    return true
end

function AgainistNode:showAgainist()
    self.ui.m_randomNode:setVisible(false)

    local knockData = self.ctrl:getDataByKey("knock")

    if knockData.againist then
        self.ui.m_againstIcon:setVisible(true)
        self.ui.m_againstText:setVisible(true)

        local againist = knockData.againist
        local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(againist.banner)
        local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
        local sf = CCLoadSprite:call("loadResource", banner)
        if sf then
            self.ui.m_againstIcon:setSpriteFrame(sf)
        end

        if againist.tname and againist.tname ~= "" then
            self.ui.m_againstText:setString(againist.tname)
        else
            self.ui.m_againstText:setString(getLang("45000268", againist.name))
        end
    end
end

function AgainistNode:refreshNode(params)
    local data = dictToLuaTable(params)

    local check = false
    if data.check and data.check == "1" then
        check = true
    end

    local captainName = ""
    for _, member in ipairs(data.members) do
        if member.captain == "1" then
            captainName = member.name
            self.captain = (member.uid == PlayerInfoController:getUid())
            break
        end
    end

    if data.tname and data.tname ~= "" and not check then
        self.ui.m_mineText:setString(data.tname)
    else
        self.ui.m_mineText:setString(getLang("45000268", captainName))
    end

    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(data.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_mineIcon:setSpriteFrame(sf)
    end
end

function AgainistNode:onEnterFrame(dt)
    local knockData = self.ctrl:getDataByKey("knock")
    local match = (knockData.match == "1")

    if not match then
        self.ui.m_randomNode:setVisible(true)

        local now = getTimeStamp()
        if now < self.matchTime then
            self.ui.m_readyNode:setVisible(true)
            self.ui.m_matchNode:setVisible(false)

            self.ui.m_timeText1:setString(format_time(self.matchTime - now))
        elseif now < self.autoMatchTime then
            self.ui.m_readyNode:setVisible(false)
            self.ui.m_matchNode:setVisible(true)

            self.ui.m_timeText2:setString(getLang("52023012", format_time(self.autoMatchTime - now)))
        else
            knockData.match = "1"
            self:playAutoDelay()
        end
        self.ui.m_pLabelTTF76:setPositionY(-20)
        self.ui.m_timeText1:setVisible(false)
    end
end

function AgainistNode:onEnter()
    self:onEnterFrame()
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)

    registerScriptObserver(self, self.refreshNode, "msg.craft.myTeam")
    registerScriptObserver(self, self.showAgainist, "msg.craft.match")
end

function AgainistNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)

    unregisterScriptObserver(self, "msg.craft.myTeam")
    unregisterScriptObserver(self, "msg.craft.match")
end

function AgainistNode:playDelay()
    local delay = cc.DelayTime:create(S_MATCH_DELAY)
    local function match() self.ctrl:match() end
    
    local callFunc = cc.CallFunc:create(match)
    local seq = cc.Sequence:create(delay, callFunc)
    self.ui.m_matchBtn:runAction(seq)

    GameController:call("showWaitInterface1", self.ui.m_matchBtn)
end

function AgainistNode:playAutoDelay()
    local delay = cc.DelayTime:create(S_MATCH_DELAY)
    local function match() self:showAgainist() end
    
    local callFunc = cc.CallFunc:create(match)
    local seq = cc.Sequence:create(delay, callFunc)
    self.ui.m_matchBtn:runAction(seq)

    GameController:call("showWaitInterface1", self.ui.m_matchBtn)
end

function AgainistNode:onClickMatch()
    if self.captain then
        self:playDelay()
    else
        LuaController:flyHint("", "", getLang("45000338"))
    end
end

return AgainistNode
