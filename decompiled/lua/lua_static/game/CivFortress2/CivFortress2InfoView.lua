--[[ 
    文明堡垒2详情
    2018.12.4   Awen
 ]]
local CivFortress2InfoView = class("CivFortress2InfoView",
    function()
        return PopupBaseView:create()
    end
)
CivFortress2InfoView.__index = CivFortress2InfoView

function CivFortress2InfoView:create(dataMap, serverId, index)
    local view = CivFortress2InfoView.new()
    Drequire("game.CivFortress2.CivFortress2InfoView_ui"):create(view, 1)
    if view:initView(dataMap, serverId, index) then
        return view
    end
end

function CivFortress2InfoView:initView(dataMap, serverId, index)
    local world = WorldMapView:call("instance")
    if nil == world then
        return false
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        dump("cityInfo is nil ~~~")
        return false
    end
    self.serverId = serverId
    self.targetUid = dataMap.uid
    local xmlData = CivFortressController:getCivFortressXmlData()
    local fortressData = xmlData[tonumber(dataMap.level)]
    if fortressData == nil then
        dump(" not fortressData data")
        return false
    end

    dataMap.status = tonumber(dataMap.status)
    dump(dataMap, "CivFortress2InfoView:initView dataMap is: ")
    self.m_dataMap = dataMap
    self.ownerUid = dataMap.uid
    self.m_fortressData = fortressData
    self.cityIndex = index
    self.m_playerName = cityInfo:getProperty("playerName")
    self.m_leagueAsn = cityInfo:getProperty("leagueAsn")
    self.m_allianceId = cityInfo:getProperty("allianceId")

    self.ui.m_labelTitle:setString(getLang("310033", self.m_playerName))    --310033={0}的文明堡垒
    local tblParams={["civFortStatus"]=dataMap.civFortStatus,["isUsedInfoView"]=true }
    local figureNode, sprType = CivFortressController:getCivFortressFigureEx(tblParams)
    self.ui.m_picNode:addChild(figureNode)
    figureNode:setPositionY(-100)

    self.ui.m_labelDef:setString(getLang("310015"))     --310015=堡垒城防值:
    self.ui.m_labelSoldier:setString(getLang("310036")) --310036=堡垒驻守士兵总数
    self.ui.m_labelTip:setString(getLang("310017"))     --310017=文明堡垒一旦放置后等级不会变化，需拆除后再次放置才能跟随城内建筑等级

    self.ui.m_upLabel:setString(getLang("building_clickbtn_speedup"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("138029"))     -- 领取
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelButton, getLang("135002"))     -- 取消建造

    require "game.particle.ParticleFireAni"
    local par = ParticleFireAni:create()
    self.ui.m_fireNode1:addChild(par)
    local par = ParticleFireAni:create()
    self.ui.m_fireNode2:addChild(par)
    
    self.beSelf = false
    self.beMyAli = false
    self.ui.m_enterButton:setVisible(false)
    self.ui.m_buttonNode2:setVisible(false)
    self.ui.m_levelUpNode:setVisible(false)
    self.ui.m_buttonNode3:setVisible(false)
    self.hasInit = false

    return true
end

function CivFortress2InfoView:onEnter()
    self:getInfoData()
    registerScriptObserver(self, self.getSppedUpBack, "CivFortressSpeedupBack")
    registerScriptObserver(self, self.levelUpBack, "CivFortressLevelupBack")
    registerScriptObserver(self, self.getDataBack, "CivFortress2InfoView:getDataBack")

    -- 获取数据
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateBuildTime() end, 1.0, false)
end

function CivFortress2InfoView:onExit()
    unregisterScriptObserver(self, "CivFortressSpeedupBack")
    unregisterScriptObserver(self, "CivFortressLevelupBack")
    unregisterScriptObserver(self, "CivFortress2InfoView:getDataBack")

    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function CivFortress2InfoView:getSppedUpBack()
end

function CivFortress2InfoView:levelUpBack(dict)
    -- dump(dict, "CivFortress2InfoView:levelUpBack dict is: ")
    if dict == nil or not self.beSelf then
        return
    end
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "CivFortress2InfoView:levelUpBack tbl is: ")

    local data = self.m_dataMap
    data.level = tonumber(tbl.level)
    data.output = tonumber(tbl.output)
    local xmlData = CivFortressController:getCivFortressXmlData()
    local fortressData = xmlData[data.level]
    if fortressData == nil then
        dump(" not fortressData data")
        return false
    end
    self.m_fortressData = fortressData
    self:initBaseInfo()
    
end

function CivFortress2InfoView:getInfoData()
    self.hasInit = false
    Dprint("CivFortress2InfoView:getInfoData:fubin "..self.serverId, self.targetUid)
    CivFortress2Controller:reqCivInfo(self.targetUid, self.serverId)
end

function CivFortress2InfoView:getDataBack(dict)
    local data = dictToLuaTable(dict)
    if data == nil then
        return
    end
    data = data.params
    data.status = tonumber(data.status)
    data.level = tonumber(data.level)
    data.lastOutputTime = (tonumber(data.lastOutputTime) or 0) / 1000
    data.buildTime = (tonumber(data.buildTime) or 0)/1000
    data.lastSettleTime = (tonumber(data.lastSettleTime) or 0)/1000
    data.removeEndTime = (tonumber(data.removeEndTime) or 0)/1000
    if data.removeEndTime > 0 then
        data.status = 3
    end
    dump(data, "CivFortress2InfoView:getDataBack(data) is: ")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    if data.infoDic.targetUid == myUid then  --之前判断永远不进，不知是否有意为之，先临时修改
        -- 如果是自己的同步下数据
        self.beSelf = true
        self.beMyAli = true
        CivFortressController.m_data.status = data.status
    else
        self.beSelf = false
        local myAllianceId = playerInfo:call("getAllianceId")
        if self.m_allianceId == myAllianceId then
            self.beMyAli = true
        else
            self.beMyAli = false
        end
    end
    self.hasInit = true

    self.m_dataMap = data
    self:initBaseInfo()

    -- 整理队伍数据
    self:initTableData()
end

function CivFortress2InfoView:initBaseInfo()
    Dprint("CivFortress2InfoView:initBaseInfo")
    local data = self.m_dataMap
    self:updateBuildTime()
    -- 等级
    self.ui.m_labelLevel:setString("Lv."..data.level)

    -- 堡垒城防值
    local defNum = tonumber(data.def) or 0
    self.ui.m_labelDef2:setString(defNum.."/"..self.m_fortressData.value_f)     

    -- 驻守士兵总数
    if data.soldierCount then
        self.ui.m_labelSoldier2:setString(data.soldierCount.."/"..data.soldierMax)
    else
        self.ui.m_labelSoldier2:setString("******/"..data.soldierMax)
    end
    
    if data.status == 1 then        -- 建造中
        self.ui.m_labelState:setString(getLang("115305"))       --115305=建造中
        self.ui.m_labelCurState:setString(getLang("115305"))    --115305=建造中

    elseif data.status == 2 then    -- 已完成
        if data.army and #data.army >= 1 then
            self.ui.m_labelState:setString(getLang("310011"))   --310011=已驻防
        else
            self.ui.m_labelState:setString(getLang("310012"))   --310012=未驻防
        end

        self.ui.m_labelCurState:setString(getLang("310221"))    --310221=生产中
        self.ui.m_labelCurState2:setString('')

    elseif data.status == 3 then    -- 拆除中
        self.ui.m_labelState:setString(getLang("310222"))       --310222=拆除中
        self.ui.m_labelCurState:setString(getLang("310222"))    --310222=拆除中

    elseif data.status == 4 then    -- 掠夺中
        self.ui.m_labelState:setString(getLang("310223"))       --310223=掠夺中
        self.ui.m_labelCurState:setString(getLang("310223"))    --310223=掠夺中

    end

    self.ui.m_enterButton:setPositionX(0)
    self.ui.m_moveNode:setVisible(false)
    if self.beSelf then
        if data.status == 1 then
            self.ui.m_enterButton:setVisible(false)
            self.ui.m_buttonNode1:setVisible(false)
            self.ui.m_buttonNode2:setVisible(true)
            self.ui.m_buttonNode3:setVisible(false)
        elseif data.status == 2 then
            self.ui.m_enterButton:setVisible(true)
            self.ui.m_buttonNode1:setVisible(true)
            self.ui.m_buttonNode3:setVisible(false)
            if (CCCommonUtilsForLua:isFunOpenByKey("civilization_fortress_v3_on")) then
                self.ui.m_enterButton:setPositionX(-135)
                self.ui.m_moveNode:setVisible(true)
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_moveButton, getLang("115343"))  -- 115343=拆除
                -- 先注释掉移动的逻辑
                -- self.ui.m_moveItemLbl:setString(getLang("139082"))
                -- -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_moveButton, getLang("139082"))     -- 115333=驻守
                -- local icon = CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(CivFortressController.m_productMoveId), "icon")
                -- self.ui.m_moveItemIcon:removeAllChildren()
                -- local spr = CCLoadSprite:call("createSprite", icon..".png")
                -- if spr then
                --     self.ui.m_moveItemIcon:addChild(spr)
                --     CCCommonUtilsForLua:setSpriteMaxSize(spr, 30, true)
                -- end
                -- -- dump(CivFortressController.m_productMoveId, "CivFortressController.m_productMoveId is: ")
                -- local tinfo = ToolController:call("getToolInfoForLua", tonumber(CivFortressController.m_productMoveId))
                -- local count = 0
                -- if tinfo then 
                --     count = tinfo:call("getCNT")
                -- end
                -- self.ui.m_moveItemNums:setString("X"..tostring(count))
                -- if count > 0 then
                --     self.ui.m_moveButton:setEnabled(true)
                -- else
                --     self.ui.m_moveButton:setEnabled(false)
                -- end

            end
            self.ui.m_buttonNode2:setVisible(false)
            
            local text = getLang("115333")  -- 115333=驻守
            if self:checkHasMyTroop() then  -- 是否有部队驻守
                text = getLang("108572")    -- 108572=返回
            end
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterButton, text)   
        elseif data.status == 3 then
            -- 拆除中
            self.ui.m_buttonNode1:setVisible(false)
            self.ui.m_buttonNode2:setVisible(false)
            self.ui.m_buttonNode3:setVisible(true)
        end
    else
        self.ui.m_enterButton:setVisible(true)
        self.ui.m_buttonNode2:setVisible(false)
        self.ui.m_buttonNode3:setVisible(false)
        local text = getLang("108572")
        if self.beMyAli then
            -- 如果有无驻守部队
            if not self:checkHasMyTroop() then
                text = getLang("115333")
            end
        else
            if not self:checkHasMyTroop() then
                text = getLang("310009") -- 310009=掠夺
            end
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterButton, text)
    end

    local b_inSelfServer = WorldController:call("isInSelfServer", self.serverId)
    if b_inSelfServer == false then
        self.ui.m_buttonNode1:setVisible(false)
        self.ui.m_buttonNode2:setVisible(false)
        self.ui.m_buttonNode3:setVisible(false)
    end
end

function CivFortress2InfoView:updateBuildTime()
    if self.hasInit == false then
        return 
    end
    -- Dprint("CivFortress2InfoView:updateBuildTime", self.hasInit, self.m_dataMap.status)

    local data = self.m_dataMap
    if data.status == 1 then        -- 建造中
        local buildTime = (tonumber(data.statusTime) or 0) / 1000
        if buildTime > 0 then
            local endTime = buildTime
            local offset = endTime - getTimeStamp()
            self.ui.m_labelCurState2:setString(format_time(offset))
        elseif self.hasInit == true then
            self:getInfoData()
        end

    elseif data.status == 3 then    -- 拆除中
        local offset = data.removeEndTime - getTimeStamp()
        if offset > 0 then
            self.ui.m_removeTime:setString(getLang("310100", format_time(offset)))
        else
            data.status = 0
            self:call("closeSelf")
        end

    elseif data.status == 4 then    -- 掠夺中
        local _gatherTime = (tonumber(data.statusTime) or 0) / 1000
        if _gatherTime > 0 then
            local endTime = _gatherTime
            local offset = endTime - getTimeStamp()
            self.ui.m_labelCurState2:setString(format_time(offset))
        else
            data.status = 0
            self:call("closeSelf")
        end

    end
end

function CivFortress2InfoView:checkHasMyTroop()
    if self.beMyAli then
        local uuid1 = WorldController:call("getMyMarchUuidToIndex", self.cityIndex)
        local uuid2 = WorldController:call("getMyMarchUuidAtIndex", self.cityIndex)
        if uuid1 ~= "" or uuid2 ~= "" then
            return true
        end
    end

    return false
end

function CivFortress2InfoView:onTouchBegan(x, y)
    return true
end

function CivFortress2InfoView:onTouchMoved(x, y)

end

function CivFortress2InfoView:onTouchEnded(x, y)
    
end

-- 堡垒移动
function CivFortress2InfoView:onMoveButtonClick()
    -- CivFortressController:fireCommonEvent("placeCivFortress")
    -- 先注释移动逻辑
    -- local tinfo = ToolController:call("getToolInfoForLua", tonumber(CivFortressController.m_productMoveId))
    -- if tinfo and tinfo:call("getCNT") > 0 then
    --     local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    --     -- dump(self.m_dataMap, "self.m_dataMap is: ")
    --     if cross and cross == - 1 then
    --         local point = WorldController:call("getPointByIndex", tonumber(self.m_dataMap.pointId))
    --         LuaWorldController:setPlaceData({
    --             type = 2,
    --             tilePoint = point,
    --             })
    --     end
    -- end
    local function remove()
        CivFortressController:removeCivFortress(self.m_dataMap.pointId)
    end
    local warningTips = getLang("310040")
    YesNoDialog:call("show", warningTips, cc.CallFunc:create(remove))
end

-- 金币加速
function CivFortress2InfoView:onUpButtonClick()
    if self.needGold == nil then
        return
    end

    local gold = GlobalDataCtr.getPlayerGold()
    if self.needGold > gold then
        LuaController:flyHint("", "", getLang("104912"))
        return
    end

    local function callBack()
        CivFortressController:speedUpCivFortress(1)
        self:call("closeSelf")
    end
    
    local dia = YesNoDialog:call("show", getLang("150657"), cc.CallFunc:create(callBack))
end

function CivFortress2InfoView:onGetButtonClick()
    local function callBack(data)
        local num = tonumber(data.gainCount)
        CivFortressController.m_data.resourceNum = 0
        local reward = {
            {
                type = "7",
                value = {
                    itemId = CivFortressController.m_productId,
                    num = tostring(num),
                },
            },
        }
        local rwdArr = luaToArray(reward)    
        PortActController:call("flyReward", rwdArr, false)
        local storage_ceiling = self.m_fortressData.storage_ceiling
        if CivFortressController.m_package_coupon then
            storage_ceiling = self.m_fortressData.storage_ceiling_2
        end
    end
    self.ui.m_getBtn:setEnabled(false)
    CivFortressController:settleCivFortress(callBack)
end

-- 驻守/返回/掠夺
function CivFortress2InfoView:onEnterButtonClick()
    -- dump("CivFortress2InfoView:onEnterButtonClick() ~~~~~")
    -- CIVILIZATION_DEF 驻守堡垒
    if self.m_dataMap.status == 3 then
        -- 拆除中
        return
    end
    if self.beMyAli then

        local marchUuid = WorldController:call("isSelfMarchAtCityIndex", self.cityIndex)
        if marchUuid ~= "" then
            -- 已驻防,返回
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(marchUuid), "marchId")
            WorldMapView:call("afterMarchCancel", dict)
            self:call("closeSelf")
            return
        else
            -- 未驻防，
            local marchUuid = WorldController:call("getMyMarchUuidToIndex", self.cityIndex)
            if marchUuid ~= "" then
                -- 有行军，返回
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(marchUuid), "marchId")
                    local view = require("game.CommonPopup.UseToolView"):create(USE_TOOL_MARCH_CANCEL, dict, "104039")
                    PopupViewController:addPopupInView(view)
            else
                -- 驻守
                local marchType = MarchMethodType.CIVILIZATION_AID
                if self.beSelf then
                    marchType = MarchMethodType.CIVILIZATION_DEF
                end
                --驻守出征上限拦截
                local marchNum = 0
                local xmlData = CivFortressController:getCivFortressXmlData()
                local curLevelData = xmlData[tonumber(self.m_dataMap.level)]
                if curLevelData and curLevelData.troop_max then
                    local troopMax = tonumber(curLevelData.troop_max)
                    marchNum = troopMax
                end
                WorldController:call("openMarchDeploy", self.cityIndex, 1, marchNum, marchType)
            end
        end
    else
        dump("CivFortress2InfoView:onEnterButtonClick ~~~~~~111111")
        if self.m_dataMap.status == 1 then
            LuaController:flyHint("", "", getLang("310008"))
            return
        end
        -- 暂未开放
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_enterButton, getLang("146337")) -- 未开放
        local function march()
            local marchType = MarchMethodType.CIVILIZATION_ATTACK
            --掠夺  出征上限拦截
            local marchNum = 0
            local xmlData = CivFortressController:getCivFortressXmlData()
            local curLevelData = xmlData[tonumber(self.m_dataMap.level)]
            if curLevelData and curLevelData.troop_max then
                local troopMax = tonumber(curLevelData.troop_max)
                marchNum = troopMax
            end
            WorldController:call("openMarchDeploy", self.cityIndex, 1, marchNum, marchType)
        end
        local warningTips = ToolController:call("getBeforeBattleWarning")
        if warningTips ~= "" then
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(march))
        else
            march()
        end
    end
end

function CivFortress2InfoView:onCancelButtonClick()
    dump("CivFortress2InfoView:onCancelButtonClick() ~~~~~~~~")
    local function callBack()
        CivFortressController:removeCivFortress(self.cityIndex)
        self:call("closeSelf")
    end
    
    local dia = YesNoDialog:call("show", getLang("310040"), cc.CallFunc:create(callBack))
end

function CivFortress2InfoView:getArmyData(data)
    local armyData = data.army
    self:initTableData()
end

function CivFortress2InfoView:initTableData()
    local function reLoad()
        self:getInfoData()
    end
    local function touchOpen()
        self.ui:setTableViewDataSource("m_listTableView", self.m_armyData)
    end

    self.m_armyData = {}
    -- 组装数据，用于显示详情
    -- self.m_armyData[1] = {type = 1, data = self.m_dataMap}
    for i, troop in pairs(self.m_dataMap.army or {}) do
        self.m_armyData[#self.m_armyData + 1] = {
            type = 2,
            civStatus = self.m_dataMap.status,
            data = troop,
            isOpen = false,
            touchOpen = touchOpen,
            ownerUid = self.ownerUid,
        }
    end
    self.ui:setTableViewDataSource("m_listTableView", self.m_armyData)
end

function CivFortress2InfoView:cellSizeForTable(tab, idx)
    local info = self.m_armyData[idx + 1]
    if info.type == 2 and info.isOpen then
        local data = info.data
        local num = #data.soldiers
        if data.petDragon then
            num = num + 1
        end

        if data.newGeneral then
            num = num + 1
        end
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local myUid = playerInfo:getProperty("uid")
        local add_ex = 0
        if self.m_dataMap.status == 2 and data.uid ~= myUid and myUid == self.ownerUid then
            add_ex = 50
        end
        return 640, math.ceil(num/2) * 100 + 130 + add_ex

    else
        return 640, 130
    end
end

function CivFortress2InfoView:onTipBtnClick()
    LuaController:call("showFAQ","45277")
end

-- 堡垒升级
function CivFortress2InfoView:onLvUpButtonClick()
    local data = self.m_dataMap
    if self.beSelf 
        and data.status == 2
        then

        local m_info = FunBuildController:call("getInstance"):call("getFunbuildForLua", 443000072) --FunBuildInfo
        local m_info_level = m_info:getProperty("level")
        if m_info_level > data.level then
            local view = Drequire("game.CivFortress.CivFortressUpgradeView"):create(data.level, m_info_level)
            PopupViewController:addPopupView(view)
        end
    end
end

-- 取消堡垒拆除
function CivFortress2InfoView:onCancelRemoveButtonClick()
    if self.m_dataMap.status == 3 then
        local offsetTime = self.m_dataMap.removeEndTime - getTimeStamp()
        if offsetTime > 0 then
            self.m_dataMap.status = 2
            self.m_dataMap.removeEndTime = 0
            CivFortressController:cancelRemoveCivFortress()
            self:call("closeSelf")
        end
        -- CivFortressController:cancelRemoveCivFortress()
    end
end

--------------------------------------------- 模块End ---------------------------------------------------------
return CivFortress2InfoView



