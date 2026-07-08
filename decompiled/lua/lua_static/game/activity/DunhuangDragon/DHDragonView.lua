-- @Author: yanwei
-- @Date: 2022-09-02 16:57:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-09-02 16:57:57
-- 敦煌龙
local DHDragonView = class("DHDragonView", PopupBaseView)

function DHDragonView:create(needLoad)
	CCLoadSprite:call("loadDynamicResourceByName", "DunHuangBoss_face")
    local view = DHDragonView.new()
    CCBLoadFile('DHDragonView', view)
    if view:initView(needLoad) then
        return view
    end
end

function DHDragonView:initView(needLoad)
    if not self:init(true, 1) then
        return false
    end
    registerNodeEventHandler(self)
    self.control = DHDragonController:getInstance()
    self.m_needLoad = needLoad -- 请求消息

    self.m_titleTxt:setString(getLang("52573001")) --52573001=敦煌魔龙
    self.m_bossStatusLbl:setString(getLang("52573002"))--52573002=空罗
    local skillPic = CCLoadSprite:createSprite("dunhuangdragon_skill.png")
    skillPic:setScale(0.5)
	self.m_skillPic:addChild(skillPic)
    self.m_skillTitle:setString(getLang("52573003"))--52573003=技能
	self.m_skillDesc:setString(getLang("52573004"))--52573004=技能描述
    self.m_lb3:setString(getLang('52571021')) --进宫
    self.m_lblSubTitle1:setString(getLang('52573007'))--52573007=削弱魔龙的血量
    return true
end

function DHDragonView:updateView()
    --boss
    self.m_pBossFigureNode:removeAllChildren()
    local bossId = self.control:getDragonData('bossId')
    local spine = self.control:addBossSpine(bossId, self.m_pBossFigureNode)
    spine:setScale(0.85)
    --time
    -- self:initEndTime()
    --兵力
    local curArmyNum = self.control:getDragonData('curArmyNum')
    local maxArmyNum = self.control:getDragonData('maxArmyNum')
    self.m_bossNumLbl:setString(getLang("52515225", CC_CMDITOA(curArmyNum), CC_CMDITOA(maxArmyNum)))
    local color = cc.c3b(116,45,4)
    local blood = self.m_clipBlood1
    blood = tolua.cast(blood, "cc.ClippingRectangleNode")
    local rect = blood:getClippingRegion()
    rect.width = 450* tonumber(curArmyNum)/tonumber(maxArmyNum)
    blood:setClippingRegion(rect)
    if tonumber(curArmyNum)<=0 then
        color = cc.RED
    end
    self.m_bossNumLbl:setColor(color)
    --skill
    local cd = self.control:getDragonData('cd')
    self.m_skillResumeTitle:setString(getLang("52573009", cd)) --52573009=每{0}分钟恢复一次
    local k2 = self.control:getDragonData('dayAttackResumeTimes')
    local tmp = string.split(k2 or "60;1",";")
	local recoverTime = tmp[1]
	local recoverCount = tmp[2]
    local attackLimit = tonumber(self.control:getDragonData('attackLimit'))
    local curAttackNum = tonumber(self.control:getDragonData('curAttackNum'))
    self.m_lbBtnMarch:setString(curAttackNum..'/'..attackLimit)
    self.m_marchResumeLbl:setString(getLang("52573005", recoverTime, recoverCount))--52573005=每{0}分钟恢复{1}次
    -- reward
    self:createScoreRewardView()
    --52573010=今日进宫还能获取{0}次奖励
    local dailyRewardCount = self.control:getDragonData('dailyRewardCount')
    self.m_lblRwd:setString(getLang('52573010', dailyRewardCount))

    --进攻
    local canAttact = true
    if tonumber(curArmyNum)<=0 then
        canAttact = false
    end
    if tonumber(curAttackNum)<=0 then
        canAttact = false
    end
    self.m_marchBtn:setEnabled(canAttact)

end

function DHDragonView:initEndTime()
    -- 倒计时
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function DHDragonView:updateTime()
    -- 刷新时间
    local stateEndTime = tonumber(self.control:getDragonData('activityEndTime') or 0)/1000
    local now = getWorldTime()
    local leftTime = stateEndTime - now
    if leftTime>=0 then -- 进行中
        leftTime = math.max(leftTime, 0)
        --182078=剩余时间:{0}
        self.m_bossLeftTimeLbl:setString(getLang('182078', CC_SECTOA(leftTime)))
    else
        -- refresh
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
    local color = cc.c3b(116,45,4)
    if leftTime<24*3600 then
        color = cc.RED
    end
    self.m_bossLeftTimeLbl:setColor(color)
end

-- 创建进度奖励显示
function DHDragonView:createScoreRewardView()
	self.m_rewardNode:removeAllChildren()
	local data = self.control:getScoreRewardData()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.m_rewardNode:addChild(view)
		end
	end
end

function DHDragonView:onClickBoxBtn()
    -- 宝箱
    local rewardId =  self.control:getDragonData('attackRewardId')
    local  reward = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
    if  table.isNilOrEmpty(reward) then
        GlobalData:call("shared"):call("requestRewardData", rewardId)
    end
    local view = Drequire("commonView.RewardListShowView"):create({
        rewardId = rewardId, 
        reward= reward,
    })
    PopupViewController:call("addPopupView", view)
end

function DHDragonView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function DHDragonView:onMarchClick()
    local curArmyNum = self.control:getDragonData('curArmyNum')
    curArmyNum = tonumber(curArmyNum) or 0
	if curArmyNum <= 0 then
        --52515274=艾德嘉已经没有士兵了，请等一下再进攻吧。
		LuaController:flyHint("", "", getLang("52515274"))
		return
	end

	local marchNum = 0
	local pointId = self.control:getDragonData('pointId')
    pointId = tonumber(pointId)
    local function func( marchInfo )
        if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
			and marchInfo:getProperty("marchType") == MarchMethodType.WORLD_HDBOSS_CAMP
			and (marchInfo:getProperty("endPointIndex") == pointId or marchInfo:getProperty("startPointIndex") == pointId)
			then
			marchNum = marchNum + 1
            return false
        end
		return true
    end

    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)

    local maxMarchNum = self.control:getDragonData('marchNum')
	if marchNum >= tonumber(maxMarchNum) then
        --52045106=同一目标只能派遣一个队列！
		LuaController:flyHint("", "", getLang("52045106"))
		return
	end

	self:onPopupReturnClick()
	WorldController:call("openMarchDeploy", pointId, 1, 0, MarchMethodType.WORLD_HDBOSS_CAMP)
end

function DHDragonView:onRankClick()

	local view = Drequire("game.activity.DunhuangDragon.DHDragonRankView"):create()
    PopupViewController:addPopupInView(view)
end

function DHDragonView:onClickTips()
	local tbl = {}
    tbl["content"] = getLang("52573008")
    tbl["title"] = getLang("108730")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
	UIComponent:call("showPopupView", 1)
end

function DHDragonView:onData()
    self:updateView()
end

function DHDragonView:onEnter()
    gNotifierCenter:listen(Events.DunhuangBossOnData, self.onData, self)
    local isLoadData = self.control:isLoadData()
    if isLoadData and not self.m_needLoad then
        self:updateView()
    else
        self.control:reqBossData()
    end
end

function DHDragonView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

return DHDragonView