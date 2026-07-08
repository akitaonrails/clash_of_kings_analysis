-- 年夜饭点建筑的菜单

local NewYearDinnerController = require('game.activity.NewYearDinner.NewYearDinnerController')
local TerritoryDinnerPopView = class('TerritoryDinnerPopView', function()
    return NewBaseTileLuaInfo:call("create")
end)

local ICON_TAG = 10

function TerritoryDinnerPopView.create( index )
    CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    local ret = TerritoryDinnerPopView.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function TerritoryDinnerPopView:initView( index )
    self.control = NewYearDinnerController:getInstance()
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then
        return false
    end
    registerNodeEventHandler(self)
    self.m_cityInfo = cityInfo

    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    local areaAid = self.m_cityInfo:getProperty("m_aArea_id")
    local m_allianceId = PlayerInfoController:getAllianceId() 
    self.isMyAlliance = false
    if areaAid ~= "" and areaAid == m_allianceId then
        self.isMyAlliance = true
    end
    if not self.isMyAlliance then
        --52512594=无法查看其他联盟的饭桌
        local desc = self.control:isDinnerNewYear() and getLang('52512594') or getLang('80000494')
        CCCommonUtilsForLua:call("flyHint", "", "", desc)
        return false
    end
    self.m_canGetReward = false
    local startTime = tonumber(self.control:getDataByKey('start2') or 0)/1000
    local endTime = tonumber(self.control:getDataByKey('end2') or 0)/1000
    local now = getTimeStamp()
    if now>=startTime and now<endTime then
        self.m_canGetReward = true
    end
    
    self:call("addToParent")

    self:refreshView()
    return true
end

function TerritoryDinnerPopView:refreshView()
    local actId = self.control:getActivityId()
    local icons = {
        [2] = "nianyefan_donate.png",
        [3] = "nianyefan_box.png"
    }
    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
        --换icon
        local btnNode = self:call("getBtnNode", index)
        local spr = btnNode:getChildByTag(ICON_TAG)
        if spr then
            spr:setSpriteFrame(CCLoadSprite:call("loadResource", icons[index]))
            if index == 3 then
                --spr:setScale(0.6) -- 年夜饭箱子图标偏小 特殊处理
            else
                spr:setScale(0.6)
            end
        end
    end

    self.inSelfServer = WorldController:call("isInSelfServer", self.m_cityInfo:getProperty("tileServerId"))
    if self.inSelfServer == false then
        -- self:call("setButtonCount", 1)
        -- setCallBack(getLang("115331"), 1, self.information, TileButtonState.ButtonInformation)
        return
    end
    
   
    if self.isMyAlliance then
        self:call("setButtonCount", 3)
        --52512573=贡献菜谱
        local btnDonateName = self.control:isDinnerNewYear() and getLang('52512573') or getLang('80000478')
        setCallBack(btnDonateName, 2, self.donate, TileButtonState.ButtonScout)
        --52512574=吃年夜饭
        local btnToEatName = self.control:isDinnerNewYear() and getLang('52512574') or getLang('80000477')
        setCallBack(btnToEatName, 3, self.eatDinner, TileButtonState.ButtonMarch)
        if not self.m_canGetReward then
            --置灰
            self:call("setButtonEnable", 3, false)
        end

      
         self:call("setButtonEnable", 2, not self.control:isRewardTime())
        

        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local allianceInfo = playerInfo:getProperty("allianceInfo")
        local rank = allianceInfo:getProperty('rank')
        if rank>=4 then
            local function callback() self:buildCancel() end
            self:call("addOneButton", getLang("624801"), TileButtonState.ButtonAllianceBuildStore, cc.CallFunc:create(callback))
        end
    else

    end

end
--详情
function TerritoryDinnerPopView:information()
    self:closeTile()
end

--捐献
function TerritoryDinnerPopView:donate()

    if   self.control:isRewardTime() then
        return 
    end 
    local view = Drequire('game.activity.NewYearDinner.NewYearDinnerDonate'):create(self.cityIndex)
    PopupViewController:addPopupInView(view)
    self:closeTile()
end
--吃年夜饭
function TerritoryDinnerPopView:eatDinner()
    --限制条件
    if not self.m_canGetReward then
        local stateStartTime = tonumber(self.control:getDataByKey('start2') or 0)/1000
        local now = getTimeStamp()
        local leftTime = stateStartTime - now
        if leftTime>=0 then -- 进行中
            leftTime = math.max(leftTime, 0)
            --52512552={0}后开饭
            local timeDialogId = self.control:isDinnerNewYear() and "52512552" or "80000476"
            LuaController:flyHint("", "", getLang(timeDialogId, CC_SECTOA(leftTime)))
        end
        self:closeTile()
        return
    end
    local scoreLimit = tonumber(self.control:getDataByKey('scoreLimit') or 500)
    local myScore = tonumber(self.control:getDataByKey('process') or 0)
    if myScore<scoreLimit then
        --52512581=您在当前联盟贡献的饭桌积分<{0}，无法领奖
        local limitDialogId = self.control:isDinnerNewYear() and "52512581" or "80000487"
        LuaController:flyHint("", "", getLang(limitDialogId, scoreLimit))
        self:closeTile()
        return
    end
    --判断队列
    local marchNum = 0
	local pointId = self.cityIndex
    pointId = tonumber(pointId)
    local function func( marchInfo )
        if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
			and marchInfo:getProperty("marchType") == MarchMethodType.WORLD_TERRITORY_DINNER_TABLE
			and (marchInfo:getProperty("endPointIndex") == pointId or marchInfo:getProperty("startPointIndex") == pointId)
			then
			marchNum = marchNum + 1
            return false
        end
		return true
    end

    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)

    local maxMarchNum = 1
	if marchNum >= tonumber(maxMarchNum) then
        --52045106=同一目标只能派遣一个队列！
		LuaController:flyHint("", "", getLang("52045106"))
		return
	end

    self.control:reqWorldMarch(self.cityIndex, MarchMethodType.WORLD_TERRITORY_DINNER_TABLE)
    self:closeTile()
end

--拆除
function TerritoryDinnerPopView:buildCancel()
    -- 确认
    local function confirmFunc()
        self.control:reqDinnerTableCancel(self.cityIndex)
        self:closeTile()
    end
    --52228076=慎重：是否需要收起{0}
    --52512593=年夜饭饭桌
    local name = self.control:isDinnerNewYear() and getLang('52512593') or getLang('80000475')
    YesNoDialog:call("show", getLang("52228076",name), cc.CallFunc:create(confirmFunc))
end

function TerritoryDinnerPopView:refreshDetail(ref)
    local data = dictToLuaTable(ref)
    if ref == nil then
        return
    end

end

function TerritoryDinnerPopView:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end

function TerritoryDinnerPopView:onEnter()
    registerScriptObserver(self, self.refreshDetail, "GET_WORLD_DETAIL_CMD_BACK")

    if not self.control:isLoadData() then
        self.control:reqData()
    end
    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.m_cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function TerritoryDinnerPopView:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function PopTerritoryDinnerPopView(cityIndex)
    -- 弹出年夜饭菜单
    local view = TerritoryDinnerPopView.create(cityIndex)
    return view
end

return TerritoryDinnerPopView
