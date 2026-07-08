
local NewAllianceBossActView = class("NewAllianceBossActView", PopupBaseView)

function NewAllianceBossActView:create(activityId,viewSize)
    
    local view = NewAllianceBossActView.new()
    local winSize =GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.allianceBossNew.NewAllianceBossActView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode1")

    if view:initView() then return view end
end

function NewAllianceBossActView:ctor()
   
end

function NewAllianceBossActView:onEnter()
    --registerScriptObserver(self, self.updateView, "allianceNewBoss.bossMainInfo")
   gNotifierCenter:listen("allianceNewBoss.bossMainInfo", self.updateView, self)
   gNotifierCenter:listen("allianceNewBoss.donate", self.onDonate, self)
end

function NewAllianceBossActView:onExit()
    gNotifierCenter:ignore("allianceNewBoss.donate", self.onDonate, self)
    gNotifierCenter:ignore("allianceNewBoss.bossMainInfo", self.updateView, self)
    gNotifierCenter:ignoreScope(self)
    --unregisterScriptObserver(self, "allianceNewBoss.bossMainInfo")
  
end

function NewAllianceBossActView:initView()
    self.ctrl = require("game.allianceBossNew.NewAllianceBossController").getInstance()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo and playerInfo:call("isInAlliance") then
        self.ui.m_node2:setVisible(false)
        self.ui.m_node1:setVisible(true)
        self.ui.m_trapNode:setVisible(true)
        self.ui.m_topNode:setVisible(true)
        self.ctrl:getCmdManager():reqBossMainInfo()
    else
        self.ui.m_node2:setVisible(true)
        self.ui.m_node1:setVisible(false)
        self.ui.m_trapNode:setVisible(false)
        self.ui.m_topNode:setVisible(false)
        self.ui.m_trapNode:setPositionY(self.ui.m_trapNode:getPositionY() + 60)
        self.ui.m_node3:setPositionY(self.ui.m_node3:getPositionY() + 60)
        self.ui.m_btnInfo:setPositionY(self.ui.m_btnInfo:getPositionY() + 60)
    end

    

    local realSize = getWinSize()
    local base_height = 852
    if CCCommonUtilsForLua:isIosAndroidPad() then
        base_height = 2048                
    end
    local dis_height = realSize.height - base_height    
    --if dis_height > 0 then
        local y = self.ui.m_node1:getPositionY()
        self.ui.m_node1:setPositionY(50)
        self.ui.m_node2:setPositionY(50)
        --self.ui.m_node3:setPositionY(50)
        self.ui.m_backBg:setPositionY(50)
    --end

    self.tabIndex = 1

    for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(self.tabIndex ~= i)
    end
    local size = self.ui.m_node1:getContentSize()
    return true
end

function NewAllianceBossActView:onDonate(params)
    self.m_bossInfo.trapProgress = params.trapProgress
	local config = self.ctrl:territoryConfigByIndex(tonumber(self.cf.index))
	local exp_arr = string.split(config.trap_level,"|")
	local level = 0
	for i = 1, #exp_arr, 1 do
		if i == 1 and tonumber(params.trapProgress) < tonumber(exp_arr[i]) then
			level = 0
		elseif i ~= 1 and tonumber(params.trapProgress) > tonumber(exp_arr[i-1]) and tonumber(params.trapProgress) < tonumber(exp_arr[i]) then
			level = i - 1
		end
	end

	local next_level = level+1
	if tonumber(params.trapProgress) > tonumber(exp_arr[#exp_arr]) then
		level = #exp_arr
		next_level = #exp_arr
	end
    self.ui.m_levelLab:setString("Lv."..level)
end

function NewAllianceBossActView:updateView(params)
    if table.isNilOrEmpty(params) then
		return
	end

    

    self.m_params = params
    self:refreshView()
    
end

function NewAllianceBossActView:refreshView()
    self.ui.m_timeLab:setString("")
    local bossInfo = nil
    self.m_bossInfo = nil
    local config = self.ctrl:getTerritoryConfig()
    local cf = nil
    for key, v in pairs(config) do
        if tonumber(v.index) == self.tabIndex then
            cf = v
            for k, value in pairs(self.m_params.bossInfo) do
                if tonumber(value.num) == tonumber(v.index) then
                    bossInfo = self.m_params.bossInfo[tonumber(v.index)]
                    self.m_bossInfo = self.m_params.bossInfo[tonumber(v.index)]
                    
                    cf.uid =bossInfo.uid
                    cf.pointId = bossInfo.pointId
                    cf.onPlace = bossInfo.onPlace
                    local scheduleTime = tonumber(self.m_params.bossInfo[tonumber(v.index)].scheduleTime)
                    if scheduleTime > 0 then
                        local utc_date = os.date("%Y-%m-%d %H:%M:%S", tonumber(self.m_params.bossInfo[tonumber(v.index)].scheduleTime)/1000) 
                        self.ui.m_timeLab:setString(getLang("52793270",utc_date))
                    end
                end
            end

        end
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_tab"..v.index], getLang(v.name))
    end

    self.ui.m_goToBtn:setVisible(false)
    self.ui.m_summonBtn:setVisible(true)
    if bossInfo and tonumber(bossInfo.beginTime) > 0 then
        self.ui.m_goToBtn:setVisible(true)
        self.ui.m_summonBtn:setVisible(false)
    end

    local btnName = getLang("52793240")
    if bossInfo and tonumber(bossInfo.onPlace) == 0  then
        btnName = getLang("10200271")
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_summonBtn, btnName)
    self.cf = cf
    if cf then
        local bossConfig = self.ctrl:getBossConfigById(cf.boss_id)
        if bossConfig then
            self.ui.m_desLab:setString(getLang("52793251",tonumber(bossConfig.summon_duration)/60))
        end
    end
    if cf == nil or bossInfo == nil then 
        return
    end
	local exp_arr = string.split(cf.trap_level,"|")
	local level = 0
	for i = 1, #exp_arr, 1 do
		if i == 1 and tonumber(bossInfo.trapProgress) < tonumber(exp_arr[i]) then
			level = 0
		elseif i ~= 1 and tonumber(bossInfo.trapProgress) > tonumber(exp_arr[i-1]) and tonumber(bossInfo.trapProgress) < tonumber(exp_arr[i]) then
			level = i - 1
		end
	end

    local next_level = level+1
	if tonumber(bossInfo.trapProgress) > tonumber(exp_arr[#exp_arr]) then
		level = #exp_arr
		next_level = #exp_arr
	end

    self.ui.m_levelLab:setString("Lv."..level)

   
end

function NewAllianceBossActView:changeTab( index )
	if self.tabIndex==index then
		return
	end
	self.tabIndex = index

    for i = 1, 2, 1 do
        self.ui["m_tab"..i]:setEnabled(index ~= i)
    end
	
    self:refreshView()
end

function NewAllianceBossActView:onTabClick(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    self:changeTab(tag)
end

-- 帮助
function NewAllianceBossActView:onClickBtnInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52793262")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end
-- 捐献
function NewAllianceBossActView:onTrapClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.cf == nil then
        return
    end
    if  self.m_bossInfo == nil or tonumber(self.m_bossInfo.onPlace) == 0  then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52793299",getLang(self.cf.name)))
        return
    end
    local data = {
        id = self.cf.uid,
        index = tonumber(self.cf.index)
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossTrapView"):create(data)
    PopupViewController:addPopupView(view)
end

-- 排行
function NewAllianceBossActView:onRankClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
   local uid = self.cf and self.cf.uid or nil
   local index = self.cf and self.cf.index or 1
    local data = {
        id = uid,
        index = tonumber(index)
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossRank"):create(data)
    PopupViewController:addPopupView(view)
end
-- 召唤
function NewAllianceBossActView:onSummonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self.cf == nil then
        return
    end
    
    if self.m_bossInfo == nil or tonumber(self.m_bossInfo.onPlace) == 0  then
        PopupViewController:call("removeAllPopupView")

        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local allianceInfo = playerInfo:getProperty("allianceInfo")

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceInfoView"), "name")
        dict:setObject(allianceInfo, "info")
        dict:setObject(CCString:create("false"), "bRef")
        LuaController:call("openPopViewInLua", dict) 
        return
    end

    local data = {
        id = self.cf.uid,
        pointId = self.cf.pointId,
        index = self.cf.index
    }
    local view = Drequire("game.allianceBossNew.NewAllianceBossSummon"):create(data)
    PopupViewController:addPopupView(view)
end

function NewAllianceBossActView:onGoToClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local point = WorldController:call("getPointByIndex", tonumber(self.cf.pointId))
	if SceneController:call("getCurrentSceneId") == 11 then
		WorldMapView:call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", 11, false, true, tonumber(self.cf.pointId))
	end
	PopupViewController:call("forceClearAll", true)
end

function NewAllianceBossActView:onJoinClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removeAllPopupView")
    LuaController:call("openJoinAllianceView")
end

return NewAllianceBossActView