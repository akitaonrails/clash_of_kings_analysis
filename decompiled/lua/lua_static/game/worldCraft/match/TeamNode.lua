local TeamNode = class("TeamNode", cc.Layer)

function TeamNode:create(size)
    return TeamNode.new(size)
end

function TeamNode:ctor(size)
    self.matchCtrl = require("game.worldCraft.match.MatchController").getInstance()
    self.battleCtrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.members = {}
    self.captain = false

    Drequire("game.worldCraft.match.TeamNode_ui"):create(self, 0, size)
    self:initNode()
end

function TeamNode:reqData()
    self.matchCtrl:reqMyTeam()
end

function TeamNode:initNode()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self:adjustNode()

    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)
    
    local x = self.ui.m_capFrontText:getPositionX()
    local size = self.ui.m_capFrontText:getContentSize()
    local bannerX = x + size.width + 28
    self.ui.m_bannerIcon:setPositionX(bannerX)
    self.ui.m_nameLabel:setPositionX(bannerX + 38)

    if self.battleCtrl:isInBattleServer() then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_battleBtn, getLang("140061"))
    end

    return true
end

function TeamNode:adjustNode()
     --小组赛赛区显示
    if self.matchCtrl:isGroupMatchNow() then
        local groupData = self.matchCtrl:getDataByKey("group")
        local zoneName = CCCommonUtilsForLua:call("getPropByIdGroup", "wcb_area", groupData.zone, "name")
        self.ui.m_zoneLabel:setString(getLang(zoneName))
    elseif self.matchCtrl:isKnockMatchNow() then
        self.ui.m_pointNode:setVisible(false)
        self.ui.m_textNode:setPositionY(self.ui.m_textNode:getPositionY() + 40)
        self.ui.m_rewardNode:setPositionY(self.ui.m_rewardNode:getPositionY() + 40)

        local size = self.ui.m_listBg:getContentSize()
        self.ui.m_listBg:setContentSize(cc.size(size.width, size.height + 40))
        self.ui.m_listNode:setContentSize(cc.size(size.width, size.height + 40))
    end
end

local function sort(m1, m2)
    if m1.captain == m2.captain then
        return atoi(m2.power) < atoi(m1.power)
    else
        return atoi(m2.captain) < atoi(m1.captain)
    end
end

function TeamNode:getCaptainName()
    for _, member in ipairs(self.members) do
        if member.captain == "1" then
            return member.name
        end
    end

    return ""
end

function TeamNode:refereshNode(parmas)
    local data = dictToLuaTable(parmas)
    self.members = data.members
    table.sort(self.members, sort)

    local mineUid = PlayerInfoController:getUid()
    self.captain = (self.members[1].uid == mineUid)
    
    self.tname = data.tname or ""
    self.check = false

    if data.check and data.check == "1" then
        self.check = true
    end

    self.ui.m_powerLabel:setString(getLang("45000263", CC_CMDITOA(data.power)))
    self.ui.m_pointLabel:setString(getLang("45000264", CC_CMDITOA(data.point)))
    
    if atoi(data.rank) > 0 then 
        self.ui.m_rankLabel:setString(getLang("45000265", CC_CMDITOA(data.rank)))
    else
        self.ui.m_rankLabel:setString(getLang("45000265", getLang("169098")))
    end

    self:signName()

    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(data.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_bannerIcon:setSpriteFrame(sf)
    end

    self.m_tableView:reloadData()
end

function TeamNode:signName()
    if self.tname == "" or self.check then
        if CCCommonUtilsForLua:isFunOpenByKey("wcb_sign") then
            self.ui.m_signBtn:setVisible(self.captain)
        end

        local captainName = self:getCaptainName()
        self.ui.m_nameLabel:setString(getLang("45000268", captainName))

        local x = self.ui.m_nameLabel:getPositionX()
        local size = self.ui.m_nameLabel:getContentSize() 
        self.ui.m_signBtn:setPositionX(x + size.width + 28)
    else
        self.ui.m_nameLabel:setString(self.tname)
    end
end

function TeamNode:onEnterFrame(dt)
    local matchData

    if self.matchCtrl:isLocalMatchNow() then
        matchData = self.matchCtrl:getDataByKey("local")
    elseif self.matchCtrl:isGroupMatchNow() then
        matchData = self.matchCtrl:getDataByKey("group")
    elseif self.matchCtrl:isKnockMatchNow() then
        matchData = self.matchCtrl:getDataByKey("knock")
    end

    local startTime = atoi(matchData.battleSt) / 1000
    local endTime = atoi(matchData.battleEt) / 1000
    local now = GlobalData:call("getTimeStamp")

    self.ui.m_unOpenNode:setVisible(false)
    self.ui.m_openNode:setVisible(true)

    if now < startTime then
        local remain = startTime - now
        self.ui.m_timeLabel:setString(getLang("45000269", format_time(remain)))
        self.ui.m_battleBtn:setEnabled(false)
    elseif startTime < now and now < endTime then
        local remain = endTime - now
        self.ui.m_timeLabel:setString(getLang("45000270", format_time(remain)))
        self.ui.m_battleBtn:setEnabled(true)
    else
        self.ui.m_timeLabel:setString(getLang("660802"))
        self.ui.m_battleBtn:setEnabled(false)
    end

    if self.matchCtrl:isKnockMatchNow() 
    and matchData.math ~= "1" then
        self.ui.m_timeLabel:setString("")
    end

    local bye = self.matchCtrl:isByeNow()
    if bye then
        self.ui.m_timeLabel:setString(getLang("45000796"))
        self.ui.m_battleBtn:setEnabled(false)
    end
end

function TeamNode:signHandler(param)
    local data = dictToLuaTable(param)
    if data.infoDic and data.infoDic.tname then
        self.tname = data.infoDic.tname
        self.check = true
    end
end

function TeamNode:onEnter()
    self:reqData()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    registerScriptObserver(self, self.refereshNode, "msg.craft.myTeam")
    registerScriptObserver(self, self.signHandler, "msg.craft.signName")
end

function TeamNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "msg.craft.myTeam")
    unregisterScriptObserver(self, "msg.craft.signName")
end

function TeamNode:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > table.getn(self.members) then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.worldCraft.match.PlayerCell"):create()
        cell:setScale(108 / 88)
    end

    local info = self.members[luaIdx]
    cell:refreshCell(info, idx)
	return cell
end

function TeamNode:numberOfCellsInTableView()
    return math.ceil(table.getn(self.members) / 5)
end

function TeamNode:numberOfGridsInCell()
    return 5
end

function TeamNode:gridSizeForTable()
    return 108, 108
end

function TeamNode:onClickRwd()
    local view = Drequire("game.worldCraft.match.WorldCraftRewardView"):create()
    PopupViewController:addPopupInView(view)
end

function TeamNode:onClickRecord()
    local view = Drequire("game.worldCraft.match.RecordView"):create()
    PopupViewController:addPopupView(view)
end

function TeamNode:onClickRank()
    local title, config = self.matchCtrl:getRankData()

    local function rankCreator(size)
        return Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                    config.id, config.name, size
                )        
    end
    
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):addCommonRankPopupView(title, rankCreator)
    if rankView then
        PopupViewController:addPopupInView(rankView)
    end
end

function TeamNode:onClickBattle()
    if self.battleCtrl:isInBattleServer() then
        self.battleCtrl:leaveBattle()
    else
        self.battleCtrl:enterBattle()
    end
end

function TeamNode:onClickRule()
    self.matchCtrl:showRule()
end

function TeamNode:onClickSign()
    local view = Drequire("game.worldCraft.match.SignNameView").new()
    PopupViewController:addPopupView(view)
    if self.check then view:beChecking(self.tname) end
end

return TeamNode