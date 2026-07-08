-- @Author: yanwei
-- @Date:   2020-01-10 17:39:10
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-16 14:41:52
-- 名城列表cell
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivListCell = class("DarkCivListCell", function ( ) 
	return CCTableViewCell:new() 
end)

function DarkCivListCell:create()
	local cell = DarkCivListCell.new()
    Drequire("game.darkCivilization.DarkCivListCell_ui"):create(cell)
    return cell	
end
	
function DarkCivListCell:ctor()
	
end

function DarkCivListCell:refreshCell(info , idx)
	self.info = info
	local state = tonumber(info.state)
	--state
	if state == 0 then
		--未开启
		self.ui.m_lblTime:setVisible(true)
		self.ui.m_lblStage:setVisible(false)
		if not self.m_entryId then
			self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
		end
		self:updateCutDown()
	else
		--开启
		self.ui.m_lblTime:setVisible(false)
		self.ui.m_lblStage:setVisible(true)
		local strStage = DarkCivilizationCtr.getInstance():getStageName(state)
    	self.ui.m_lblStage:setString(strStage)
		if self.m_entryId then
			self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		end
	end
	--name
	local control = DarkCivilizationCtr.getInstance()
	local cityIdx = self.info.pointId
	local name = getLang(control:getCityProByIndex('k4', cityIdx))
	local pos = WorldController:call('getPointByIndex', tonumber(cityIdx))
	local nameTab = {name,' (',pos.x,',',pos.y,')'}
	self.ui.m_cityName:setString(table.concat(nameTab))
	local strPic = control:getDarkCivIcon(cityIdx)
	self.ui.m_sprCity:setSpriteFrame(CCLoadSprite:call("loadResource", strPic, CCLoadSpriteType.CCLoadSpriteType_AVATARICON))
	self.ui.m_sprCity:setScale(1.5)
	--alliance
	local leagueAsn = self.info.leagueAsn or ''
	local desc = ''
	if leagueAsn ~= '' then
		desc = getLang('9711738')..leagueAsn
		self.ui.m_lblLord:setVisible(true)
		--盟主
		local lord = self.info.lord or ''
		self.ui.m_lblLord:setString(getLang('105403')..lord)
	else
		desc = getLang('9711738')..getLang('623952')--占领联盟：无
		self.ui.m_lblLord:setVisible(false)
	end
    self.ui.m_lblAlliance:setString(desc)

end

function DarkCivListCell:updateCutDown( dt )
	local nowTime = getTimeStamp()
    local timeDesc = getLang(9711724) --开启时间
    --开始结束的倒计时
    local leftTime = atoi(self.info.startTime)/1000-nowTime;
    leftTime = math.max(0, leftTime)
    local _stamp = format_time(leftTime)
    local content = table.concat({timeDesc, ' (', _stamp, ')'}, '')
    self.ui.m_lblTime:setString(content)
end

function DarkCivListCell:onClickGo(  )
	--点击前往
	local pointId = tonumber(self.info.pointId)
	local point = WorldController:call("getPointByIndex", pointId)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, pointId)
    end
    PopupViewController:call("forceClearAll", true)
end

function DarkCivListCell:onEnter(  )
	
end

function DarkCivListCell:onExit(  )
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

return DarkCivListCell