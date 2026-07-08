

local BattleController = class("BattleController")
local instance

function BattleController.getInstance()
    if not instance then 
        instance = BattleController.new() 
    end
    return instance
end

function BattleController:ctor()
    self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    self.cmd = require("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleCmd").new()
	self.skill = require("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleSkill").new()	
	
	self.cityInSafe = true
    self.moveCdEndTime = 0
    self.attackCdEndTime = 0
    self.safeCdEndTime = 0
end

function BattleController:getEndTime()
    return self.ctl.endTime
end

function BattleController:setView(view)
    self.view = view
	registerScriptObserver(self, self.playSkill, "AtlantisBossRaid_PlaySkill")
	registerScriptObserver(self, self.onCityMove, "RaidSystem_cityMove")
    registerScriptObserver(self, self.onLeaveFight, "RaidSystem_leave_fight")
    registerScriptObserver(self, self.onOver, "RaidSystem_Over")
    registerScriptObserver(self, self.onMarch, "RaidSystem_map_march") --地图发出的消息，玩家出征了
    registerScriptObserver(self, self.onCityHp, "RaidSystem_city_hp")
	registerScriptObserver(self, self.onSkillCdEnd, "AtlantisBossRaid_skill_cd_end")
	self.firstGetBaseInfo = true
end

function BattleController:setMap(map)
    self.tileMap = map
end

function BattleController:getBaseInfo()
    local callback = function(data) 
		self.baseinfo = data
		if self ~= nil and self.updateView ~= nil then 
			self.moveCdEndTime = self:timeStampTos(data.moveCdEndTime)
			self.attackCdEndTime = self:timeStampTos(data.attackCdEndTime)
			self.safeCdEndTime = self:timeStampTos(data.safeCdEndTime)
			local isSafe = data.isSafe == "1"
			self.tuid = data.tArray[1].uid
			self.tname = data.tArray[1].name
			self.armyNum = data.marchMaxNum
			self.armyLevel = data.soldierAverageLevel
			self:safeStatusChange(isSafe, data)
			--如果是第一次请求，那么要提取技能预警数据，并发送消息
			self:checkFirstSkillData(data)
		end
	end
	--请求副本基础信息
	self.cmd:reqBattleInfo( self.ctl.raidId, callback)
end

--如果是第一次请求，那么要提取技能预警数据，并发送消息
function BattleController:checkFirstSkillData(data)
	if not self.firstGetBaseInfo then return end 
	self.firstGetBaseInfo = false
	for _, v in pairs(data.bossArray[1].skillArray) do
		if v.targetPoints ~= nil then 
			local d = {}
			d.pointX = v.x
			d.pointY = v.y
			d.skillType = v.skillType
			d.skillId = v.configId
			d.cdEndTime = v.cdEndTime
			d.targetPoints = v.targetPoints
			d.x = v.x
			d.y = v.y
			RaidSystem.getInstance():pushNewDungeonSkillWarning( d )
		end
	end
end

function BattleController:safeStatusChange(isSafe, baseinfo)
	self.cityInSafe = isSafe
	if self.tileMap then self.tileMap.canMarchAction = not self.cityInSafe end
	self:updateView(baseinfo)
end

function BattleController:updateCurrentPlayerHp(hp)

	if not self.baseinfo then return end 
	self.userHp = tonumber(hp)
	self.baseinfo.userHp = tonumber(hp)
	if self.view == nil then return end 
	self.view:JustUpdateBottomHp( self.userHp )
end

function BattleController:updateView(baseinfo)
	if self.view == nil then return end 
    self.view:updateTop(baseinfo, self:getEndTime())
	self.view:updateBottomAttack(baseinfo, self.cityInSafe)
	self.view:updateBottomDeath(baseinfo, self.cityInSafe)
	self.view:updateBottomInfo(baseinfo)
end

function BattleController:playSkill()
	local data = RaidSystem.getInstance().skillData
	if self.tileMap then self.skill:play(self.tileMap, data) end
	self:getBaseInfo()
end

--尝试退出战斗
function BattleController:tryLeaveBattle(callback)
    local YesNoDialog2 = Drequire('game.CommonPopup.YesNoDialog2')
	local view = YesNoDialog2.create(getLang("52585171"), getLang("52585051"), function ()
		--这里需要判断，如果是坦克则不能退出，非坦克可以退出
		self.cmd:reqLeaveFight( self.ctl.raidId, function(tbl)
			if tbl.success == "1" then 
				--成功退出，等待推送
				if self.view ~= nil then
					if callback then 
						callback()
					end 
					self.view:closeSelfView()
				end
			else
				--无法退出，继续游戏
				LuaController:flyHint("", "", getLang("52585104")) --52585104=当前角色无法退出游戏
			end
		end)
	end)
	PopupViewController:addPopupView(view)
end

function BattleController:onCityMove()
	self:getBaseInfo()
	local data = RaidSystem.getInstance().cityMoveData
    if PlayerInfoController:getUid() == data.moveUid then --当前玩家自己移动了
		local isSafe = data.isSafe == "1"
		if isSafe then
			self.safeCdEndTime = self:timeStampTos( data.cdEndTime)
		else
			self.moveCdEndTime = self:timeStampTos( data.cdEndTime)
		end
        self:safeStatusChange(isSafe, self.baseinfo)
		if isSafe then --玩家被打回到安全区
			if self.tileMap then 
				local tipsView = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleDeathTips"):create(self.tileMap, data.nowPointX, data.nowPointY )
				PopupViewController:addPopupView(tipsView)
			end
		end
    end
end

--有玩家退出战斗 推送
function BattleController:onLeaveFight()
	local data = RaidSystem.getInstance().leaveFightData
    if data.uid ~= PlayerInfoController:getUid() and self.tileMap then 
		--其他玩家退出了，更新一下地图的城堡
		self.tileMap:rmPlayer(data.x, data.y, data.uid)
        return
    end
end

--回血推送
function BattleController:onCityHp()
	local data = RaidSystem.getInstance().cityHp
	if self.tileMap then 
		self.tileMap:setCityTileHp( data.x, data.y, data.hp )
	end
    if data.uid == PlayerInfoController:getUid() then 
		if self.view ~= nil then
			self.view:showAttackEffect()
		end
		self:getBaseInfo()
	end
end

--显示士兵数量
function BattleController:showArmyNum()
	LuaController:flyHint("", "", getLang("52585145", self.armyNum)) --52585145=领主拥有的士兵数量:{0}
end

--显示士兵等级
function BattleController:showArmyLevel()
	LuaController:flyHint("", "", getLang("52585146", self.armyLevel)) --52585146=领主士兵的平均等级:{0}
end

--战斗结束
function BattleController:onOver()
	
end

function BattleController:onMarch()
	self:getBaseInfo()
end

function BattleController:onSkillCdEnd()
	-- self:getBaseInfo()
end

function BattleController:clean()
    self.view = nil 
    self.tileMap = nil
	unregisterScriptObserver(self, "AtlantisBossRaid_PlaySkill")
	unregisterScriptObserver(self, "RaidSystem_cityMove")
    unregisterScriptObserver(self, "RaidSystem_leave_fight")
    unregisterScriptObserver(self, "RaidSystem_Over")
    unregisterScriptObserver(self, "RaidSystem_map_march")
    unregisterScriptObserver(self, "RaidSystem_city_hp")
    unregisterScriptObserver(self, "AtlantisBossRaid_skill_cd_end")
end

function BattleController:timeStampTos(t)
    return self:msTos(t) - getTimeStamp()
end

function BattleController:msTos(t)
    return tonumber(t)/1000
end

return BattleController