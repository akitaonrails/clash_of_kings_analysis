--天空战场集结(矿车和女神的集结UI)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local SkyAssembleView = class("SkyAssembleView", function()
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

-- bType  0,移动点集结 1，固定点建筑集结

function SkyAssembleView:create(bType,data)
    local view = SkyAssembleView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyAssembleView_ui"):create(view, 0)
    if view:initView(bType,data) == false then
        return nil
    end
    return view
end

function SkyAssembleView:initView(bType,data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
   
    self.bType = bType
    self.data = data
    self.isSuperRally = 0 --cc.UserDefault:getInstance():getIntegerForKey("isSuperRally", 0)

    self:setHDPanelFlag(true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByName", "diy_mass_face");

    self.ui.m_infoTxt:setString(getLang("115132"));
    self.ui.m_descTxt:setString(getLang("52661356"))
    self.ui.m_diyRallyNode:setVisible(false)
    self.ui.m_nomalBgNode:setVisible(false)
    self.ui.m_rallyBgNode:setVisible(true)
    self.ui.m_ctimesLb:setVisible(not skyController.getInstance():isbattlefieldOfficialAndLeader())
    
    self.ui.m_diyHelp:setVisible(true)
    
    -- 超级集结
    if CCCommonUtilsForLua:isFunOpenByKey('sky_open_super_camp_team') and skyController.getInstance():isbattlefieldOfficialAndLeader() then   
        self.ui.m_superRallyNode:setVisible(true)          
    else
        self.isSuperRally = 0
        self.ui.m_superRallyNode:setVisible(false)
    end
    -- 狮鹫 不能超级集结
    if skyController.getInstance():isSkyBattlefield() and data.type == WorldCityType.ActBossTile then
        self.ui.m_superRallyNode:setVisible(false)
    end

    self.dataCtrl = SBFMController.getInstance()
    self:refreshView()

    return true
end


function SkyAssembleView:onEnter()
    -- 获取集结已使用次数
	registerScriptObserver(self, self.refreshTimes, "AssembleTimesMsg")
    skyController.getInstance():reqAssembleTimes()
end

function SkyAssembleView:onExit()
    unregisterScriptObserver(self, "AssembleTimesMsg")
end

function SkyAssembleView:getRallyTime()

    local rallyTimeMinutes = {
        1, 10, 30, 60
    }

    local timeStr =   CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_fight_miracle","k1")
    if timeStr and timeStr ~= "" then 
		rallyTimeMinutes = string.split(timeStr,";")
	end 
  
    return rallyTimeMinutes
end
-- 获取可集结的最大次数
function SkyAssembleView:getAssembleTimes()
    local assembleTimes = {
        3, 3
    }
    local k1Str =   CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_camp_gather_fight","k1")
    if k1Str and k1Str ~= "" then 
		assembleTimes[1] = tonumber(k1Str)
	end 
    local k2Str =   CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_camp_gather_fight","k2")
    if k2Str and k2Str ~= "" then 
		assembleTimes[2] = tonumber(k2Str)
	end 
    return assembleTimes
end
function SkyAssembleView:refreshTimes(tbl)
    local data = dictToLuaTable(tbl)
    self.m_AssembleTimes = data
    self:upTimes()
end
-- 刷新集结次数
function SkyAssembleView:upTimes()
    if table.isNilOrEmpty(self.m_AssembleTimes) then
        return
    end
    self.ui.m_timesLb:setString("")
    self.ui.m_ctimesLb:setString("")
    self.m_useTimes = {}
    local index = self.isSuperRally
    table.insert(self.m_useTimes,tonumber(self.m_AssembleTimes.usedCampTeamNum))
    table.insert(self.m_useTimes,tonumber(self.m_AssembleTimes.usedSuperCampTeamNum))
    local maxTimes = self:getAssembleTimes()
    local remaining_times =  maxTimes[index+1] - self.m_useTimes[index+1]
    if remaining_times < 0 then
        remaining_times = 0
    end
    local times_str = "("..tostring(remaining_times).."/"..tostring(maxTimes[index+1])..")"
    if self.m_useTimes[index + 1] < 0 then
        times_str = ""
    end
    if index == 1 then
        self.ui.m_timesLb:setString(times_str)
    else
        self.ui.m_ctimesLb:setString(times_str)
    end
    
end

function SkyAssembleView:refreshView()
    local rallyTimeMinutes = self:getRallyTime()

    -- self.ui.m_superRallySp:setSpriteFrame(CCLoadSprite:call("loadResource", "common1_superRally.png"))

    local mul = 1.0 - CCCommonUtilsForLua:call("getEffectValueByNum", 240) / 100
    if mul <= 0 then
        mul = 1
    end
    local sub = CCCommonUtilsForLua:call("getEffectValueByNum", 416)
    for k, v in pairs(rallyTimeMinutes) do
        local timeStr = v
        timeStr = timeStr..getLang("115133")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..k], timeStr)
    end

    self:onBtnEnable(true)
    self:refreshSuperRallyState()

end
function SkyAssembleView:refreshSuperCampDesc()
    -- body
   local cityInfo = WorldController:call('getCityInfoByIndex',  self.cityIndex)
   if nil == cityInfo then
       return 
   end
   local luamap = cityInfo:call("getLuaMap")
   if not luamap.level then return end
   local k2 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "super_camp_reward", "k2") 
   local isSpecial = luamap.level == k2
   self.ui.m_lbdescSP:setVisible(isSpecial)
   if isSpecial then
     self.ui.m_lbdescSP:setString(getLang("671418",luamap.attack_num or 0))
   end
   
end
function SkyAssembleView:switchPercentRallyState()
    if self.isPercentRally ~= 0 then
        self.isPercentRally = 0
    else
        self.isPercentRally = 1
    end
    self:refreshPercentRallyState()
    cc.UserDefault:getInstance():setIntegerForKey("isPercentRally", self.isPercentRally)
    cc.UserDefault:getInstance():flush()
end

function SkyAssembleView:refreshPercentRallyState()
    local frame
    local words
    if self.isPercentRally == 0 then
        frame = CCLoadSprite:call("getSF", "diy_mass_on.png")
        words = getLang("9441275")
    else
        frame = CCLoadSprite:call("getSF", "diy_mass_off.png")
        words = getLang("9441274")
    end

    if frame then
        self.ui.m_diyRallySp:setSpriteFrame(frame)
    end
    self.ui.m_diyRallyLb:setString(words)
end
  --6级超级营地 显示消耗次数
function SkyAssembleView:switchSuperRallyState()
    -- body
    if self.isSuperRally ~= 0 then
        self.isSuperRally = 0
    else
        self.isSuperRally = 1
    end
   self:refreshSuperRallyState()
   cc.UserDefault:getInstance():setIntegerForKey("isSuperRally", self.isSuperRally)
   cc.UserDefault:getInstance():flush()
   self:upTimes()
end

function SkyAssembleView:refreshSuperRallyState()
    local frame
    local words
    local des
    if self.isSuperRally == 0 then
        frame = CCLoadSprite:call("getSF", "tile_pop_icon7.png")
        words = getLang("163003")
        des = getLang("52661356")
    else
        frame = CCLoadSprite:call("getSF", "common1_superRally.png")
        words = getLang("163004")
        des = getLang("380041")
    end

    if frame then
        self.ui.m_superRallySp:setSpriteFrame(frame)
    end
    self.ui.m_superRallyLb:setString(words)
    self.ui.m_descTxt:setString(des)
end

function SkyAssembleView:onBtnEnable(able)
    for i = 1, 4 do
        self.ui["m_btn"..i]:setEnabled(able and true or false)
        CCCommonUtilsForLua:call("setButtonSprite", self["btn"..i], able and "but_blue.png" or "Btn_grey.png")
    end
end

function SkyAssembleView:onTouchBegan(x, y)
    self.touchToRemove = nil
    if not touchInside(self.ui.m_viewBg, x, y) then
        self.touchToRemove = 1
        return true
    elseif touchInside(self.ui.m_percentRallyBg, x, y) then
        return true
    end
    if  touchInside(self.ui.m_superRallySp, x, y) then
        return true
    end
end

function SkyAssembleView:onTouchEnded(x, y)
    if self.touchToRemove == 1 and not touchInside(self.ui.m_viewBg, x, y) then
		PopupViewController:call("removePopupView", self)
    end
    if self.ui.m_diyRallyNode:isVisible() and  touchInside(self.ui.m_percentRallyBg, x, y) then
        self:switchPercentRallyState()
    end
    if self.ui.m_superRallyNode:isVisible() and touchInside(self.ui.m_superRallySp, x, y) then
        self:switchSuperRallyState()
    end
end

function SkyAssembleView:onClickBtn1()
    self:doMarchDeploy(1)
end

function SkyAssembleView:onClickBtn2()
    self:doMarchDeploy(2)
end

function SkyAssembleView:onClickBtn3()
    self:doMarchDeploy(3)
end

function SkyAssembleView:onClickBtn4()
    self:doMarchDeploy(4)
end

function SkyAssembleView:onClickBtnDiyHelp()
    local view = TipsView:call("create", getLang("9441279"), 0)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function SkyAssembleView:doMarchDeployMarch(idx)
    local marchInfo = self.data
    local assembleData = {}
    assembleData.isTeam = 1
    assembleData.wtIndex = idx
    assembleData.isSuper = self.isSuperRally
    local view = Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(-171, marchInfo.uuid, "SBFM_COMMERCIAL_ATTACK",nil,assembleData)
    PopupViewController:addPopupInView(view)
    self.dataCtrl:getMarchTime(marchInfo.uuid)
   
end 

function SkyAssembleView:doMarchDeployBuild(idx)
    -- data.type = SKYBATTLEFIELD_GATE_WAY
    -- data.index =  self.cityIndex
    -- data.config =   self.luaMap
    -- <ItemSpec id="54191601" pointType="420" x="349" y="3" type="1" npc="" city_def="-1" max_contains="2000000"/>
    -- <ItemSpec id="54191602" pointType="422" x="349" y="49" type="1" npc="" city_def="1000000" max_contains="1000000"/>
    local  soldiersNumMax = 0
    if self.data.type == WorldCityType.ActBossTile  then 
        soldiersNumMax = 0
    else 
        local configId = self.data.config.sky_build_id
        local buildData = skyController.getInstance():getBuildData(configId)

        if buildData then 
            soldiersNumMax = tonumber(buildData.max_contains or 0 ) 
        end 
        
    end 
 
    WorldController:call("openMarchDeploy", self.data.index, 1, soldiersNumMax,MarchMethodType.CAMP_TEAM_BATTLE, idx, "", 0, 1.0, self.isSuperRally, false, 0,0)
end

function SkyAssembleView:doMarchDeploy(idx)
     
    if self.bType == 0 then 
        self:doMarchDeployMarch(idx)
    elseif self.bType == 1 then 
        self:doMarchDeployBuild(idx)
    end 
    PopupViewController:call("removePopupView", self)
end


return SkyAssembleView