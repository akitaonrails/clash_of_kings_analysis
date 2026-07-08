-- @Author: yanwei
-- @Date:   2019-11-25 12:05:57
-- @Last Modified by:   jiaweiwei
-- @Last Modified time: 2020-02-09 13:16:13
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivDetailView = Drequire('game.darkCivilization.DarkCivDetailView')
local DarkCivRewardView = Drequire('game.darkCivilization.DarkCivRewardView')
local DarkCivRallyView = Drequire('game.darkCivilization.DarkCivRallyView')
DarkCivilizationTile = class('DarkCivilizationTile', function()
    return NewBaseTileLuaInfo:call("create")
end)

function DarkCivilizationTile:create( index )
    --开关
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("dark_civilization")
    local isShow = CCCommonUtilsForLua:isFunOpenByKey("dark_civilization_show")
    --跨服
    local crossId = PlayerInfoController:getCrossFightSrcServerId()
    if isOpen and isShow and crossId==-1 then
        local tile = DarkCivilizationTile.new(index)
        if tile:initView(index) then
            return tile
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("152622"))
    end
    return nil
end

function DarkCivilizationTile:ctor(index)
end

function DarkCivilizationTile:initView( index )
	-- body
    registerNodeEventHandler(self)
	self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    self.playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.cityIndex = index
    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end
    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    --0-关闭 1、2、3-三个阶段
    self.state = atoi(self.luaMap.state) or 0
    self.canMarch = false --第三阶段是否可以集结
    local control = DarkCivilizationCtr.getInstance()
    control:parseCityInfo(cityInfo, index)
    self.digTimes = 0 --第二阶段挖宝次数限制

    self:call("addToParent")

    self:refreshView()
	return true
end

function DarkCivilizationTile:refreshView()
    if self.cityInfo == nil then
        return
    end
    --test yanwei
    -- self.state = 2
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)--名字
        self:call("setButtonState", index, state)--图片
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))--回调 
    end
    if self.state == 0 then
        --详情、奖励
        self:call("setButtonCount", 2)
        setCallBack(getLang("102271"), 2, self.clickDetail, TileButtonState.ButtonInformation)--详情
        setCallBack(getLang("102139"), 3, self.clickReward, TileButtonState.ButtonBarracks_Reward)--奖励

    elseif self.state == 1 then
        self:call("setButtonCount", 3)
        setCallBack(getLang("102271"), 2, self.clickDetail, TileButtonState.ButtonInformation) -- 详情
        setCallBack(getLang("108726"), 3, self.clickDeclareWar1, TileButtonState.ButtonRally) -- 宣战
        setCallBack(getLang("102139"), 1, self.clickReward, TileButtonState.ButtonBarracks_Reward) --奖励
    elseif self.state == 2 then
        self:call("setButtonCount", 3)
        setCallBack(getLang("102271"), 2, self.clickDetail, TileButtonState.ButtonInformation) -- 详情
        setCallBack(getLang("9711736"), 3, self.clickRemove, TileButtonState.ButtonRally) -- 挖掘
        setCallBack(getLang("102139"), 1, self.clickReward, TileButtonState.ButtonBarracks_Reward) --奖励

        --添加挖宝的次数限制
        self.lblDig = cc.Label:create()
        self.lblDig:setSystemFontSize(20)
        self.lblDig:setColor(cc.c3b(255, 255, 255))
        self:call('getNode', 1):getParent():addChild(self.lblDig)
        self.lblDig:setPositionY(-5)
    elseif self.state == 3 then
        local allianceId = self.cityInfo:getProperty("allianceId")
        --test yanwei
        local myAllianceId = self.playerInfo:call("getAllianceId")
        if myAllianceId ~= "" and myAllianceId == allianceId then
            --自己联盟占领了
            self:call("setButtonCount", 4)
            setCallBack(getLang("102271"), 2, self.clickDetail, TileButtonState.ButtonInformation)--详情
            setCallBack(getLang("9711735"), 5, self.clickTroopDetail, TileButtonState.ButtonCOSSoldireInfo)--部队详情
            setCallBack(getLang("102139"), 4, self.clickReward, TileButtonState.ButtonBarracks_Reward)--奖励
            setCallBack(getLang("110067"), 3, self.clickTeamHelp, TileButtonState.ButtonRally)--组队援助
        else
            self:call("setButtonCount", 4)
            setCallBack(getLang("102271"), 2, self.clickDetail, TileButtonState.ButtonInformation)--详情
            setCallBack(getLang("108722"), 5, self.clickDetect, TileButtonState.ButtonScout)--侦查
            setCallBack(getLang("102139"), 4, self.clickReward, TileButtonState.ButtonBarracks_Reward)--奖励
            setCallBack(getLang("108726"), 3, self.clickDeclareWar3, TileButtonState.ButtonRally)--宣战
        end
    end
end

function DarkCivilizationTile:checkAlliance(  )
    --判断加入联盟
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local isInAlliance = playerInfo:call("isInAlliance") 
    if not isInAlliance then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))--108105=未加入联盟
        return false
    end
    return true
end

function DarkCivilizationTile:clickDetail()
	-- 详情
    local view = DarkCivDetailView:create(1)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function DarkCivilizationTile:clickReward()
	-- 奖励
    local view = DarkCivRewardView:create(1)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function DarkCivilizationTile:clickDeclareWar1( ... )
    -- 宣战 即超级集结 第一阶段
    if not self:checkAlliance() then
        return
    end
    
    local view = DarkCivRallyView:create(self.cityIndex, MarchMethodType.DarkCivOne)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function DarkCivilizationTile:clickDeclareWar3( ... )
    -- 宣战 即超级集结 第三阶段
    if not self:checkAlliance() then
        return
    end
    
    if not self.canMarch then
        --9711765=无法参与占领，加入联盟时间不足或者已参与其他古迹占领
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9711765"))
        return
    end
    local view = DarkCivRallyView:create(self.cityIndex, MarchMethodType.DarkCivThree)
    PopupViewController:addPopupView(view)
    self:closeTile()
end

function DarkCivilizationTile:clickRemove( ... )
    -- 拆除
    if self.digTimes == 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169948"))--169948=剩余次数不足
        return
    end
    WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.DarkCivTwo)
    self:closeTile()
end

function DarkCivilizationTile:clickTroopDetail( ... )
    -- 部队详情
    -- SoundController:call("playEffects", Music_Sfx_click_button)
    
    local uuid = ""
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")
    for k, v in pairs(marchInfo) do
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("endPointIndex") == self.cityIndex then
            uuid = v:getProperty("uuid")

            if v:getProperty("teamUid") ~= "" then
                uuid = v:getProperty("teamUid")
            end
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TroopBuildingDetailView"), "name")
    dict:setObject(CCString:create(uuid), "uuid")--marchId
    dict:setObject(CCString:create(tostring(self.cityIndex)), "pointId")
    LuaController:call("openPopViewInLua", dict)
    self:closeTile()
end

function DarkCivilizationTile:clickTeamHelp( ... )
    -- 第三阶段组队援助
    self:clickDeclareWar3()
end

function DarkCivilizationTile:clickDetect( ... )
    -- 侦查
    -- 判断uid为空时不能侦查
    local uid = self.luaMap.uid
    if uid == nil or uid == '' then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9490080"))
        return
    end
    -- 破罩
    local detect = function ()
        WorldController:call("openScoutView", self.cityIndex)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(detect))
    else
        detect()
    end
    self:closeTile()
end

function DarkCivilizationTile:closeTile()
	--关闭
    self = tolua.cast(self, "NewBaseTileLuaInfo")  
    self:call("closeThis")
end

function DarkCivilizationTile:refreshDetail( dict )
	-- body
	if dict == nil then
        return
    end
    dict = tolua.cast(dict, "CCDictionary")
    postNotification(MSG_DARKCIV_UPDATE_PROGRESS, dict)
    local data = dictToLuaTable(dict)
    self.canMarch = (tonumber(data.canMarch) == 1)
    
    --挖掘次数
    if self.state == 2 then
        self.digTimes = tonumber(data.digTimes) or 0
        if self.lblDig then
            self.lblDig:setVisible(true)
            self:call('setButtonEnable', 3, true)
            if self.digTimes == -1 then
                self.lblDig:setVisible(false)
            elseif self.digTimes == 0 then
                 self:call('setButtonEnable', 3, false)
                self.lblDig:setString(getLang('169948'))--169948=剩余次数不足
            else
                self.lblDig:setString(getLang('103993', self.digTimes))--103993=剩余次数：{0}
            end
        end
    end
end

function DarkCivilizationTile:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")
    --点击详情   
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function DarkCivilizationTile:onExit()
	-- body
	unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

return DarkCivilizationTile
