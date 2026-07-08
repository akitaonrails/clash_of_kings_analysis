-- @Author: yanwei
-- @Date: 2021-05-14 11:28:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-05-14 11:28:11
-- 建筑按钮配置的基类
local NCBtnsConfigBase = class('NCBtnsConfigBase')

function NCBtnsConfigBase:ctor(buildingKey)
    -- 初始化
    self.m_buildingKey = buildingKey
    self.m_dataList = {}
    self:initData()
end

function NCBtnsConfigBase:initData()
    -- 子类实现
    self:addDetailBtn()
    self:addUpBtn()
    self:addFunBtn()
end

function NCBtnsConfigBase:addDetailBtn()
    -- 详情按钮
    local param = {
        icon = "build_info_icon.png",
        text = "102271",    --详情
        callback = function ()
            CCSafeNotificationCenter:postNotification("msg_main_scence_savePos")

            -- local dict = CCDictionary:create()
            -- dict:setObject(CCString:create("openFunBuildView"), "name")
            -- dict:setObject(CCString:create(self.m_buildingKey), "buildingKey")
            -- LuaController:call("openPopViewInLua", dict)
            local view = Drequire('game.NightCity.building.NCFunBuildView'):create(self.m_buildingKey)
            PopupViewController:addPopupInView(view)

            CCSafeNotificationCenter:postNotification("msg_scence_build_focus2", CCString:create(tostring(self.m_buildingKey)))
            
            self:hideBtnsView()

            
        end
    }
    table.insert(self.m_dataList, param)
end

function NCBtnsConfigBase:addUpBtn()
    -- 升级按钮
    local buildType = math.floor(self.m_buildingKey / 1000)
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
    self.m_qid = QID_MAX
    local isTmp = false
    if qType > 0 then
        isTmp = true
        self.m_qid = QueueController:call("getMinTimeQidByType", qType)
    end

    local buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingKey)
    if not buildInfo then return end

    local state = buildInfo:getProperty("state")
    if state == FUN_BUILD_NORMAL then
        if self.m_qid == QID_MAX then --空闲
            local param = {
                icon = "build_up_icon.png",
                text = "102270",    --升级
                callback = function ()
                    local maxLv = buildInfo:getProperty("maxLv")
                    local level = buildInfo:getProperty("level")
                    if maxLv <= level then
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102103"))
                    else
                        self:openBuildUpgradeView()

                        LogController:postEventLog("Upgrade_NightCity", {buildKey = tostring(self.m_buildingKey)})
                    end

                    self:hideBtnsView()
                end
            }
            if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade_btnani") then
                param.btnAni = "Particle"
            end
            table.insert(self.m_dataList, param)
        else

        end
    else
        self.m_qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_BUILDING, tostring(self.m_buildingKey))
        local param = {
            key = "acc_gold", --金币加速
            qid = self.m_qid,
        }
        table.insert(self.m_dataList, param)


        self:onUpdateToolBtn(0)
    end
end

function NCBtnsConfigBase:onUpdateToolBtn(accType)
    local toolId = 0

    if accType == 0 then
        local funOn = CCCommonUtilsForLua:isFunOpenByKey("speedup_new")
        toolId = ToolController:call("getSPDItem", ItemSpdMenu.ItemSpdMenu_City) 
    else
        
    end

    if toolId <= 0 then return end
    local tInfo = ToolController:call("getToolInfoForLua", toolId)
    if tInfo:call("getCNT") <= 0 then return end

    local param = {
        icon = CCCommonUtilsForLua:call("getIcon", tostring(toolId)),
        text = "104903",
        callback = function()
            require("game.speedup.UseSpeedUpController").getInstance():openUI(ItemSpdMenu.ItemSpdMenu_City, self.m_buildingKey, self.m_qid)
            
            self:hideBtnsView()
        end
    }
    table.insert(self.m_dataList, param)
end

function NCBtnsConfigBase:addFunBtn()
    dump("override me if necessary")
end

-- 打开建筑升级
function NCBtnsConfigBase:openBuildUpgradeView()
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt_upgrade") then
        local params = {buildId=self.m_buildingKey, cityType=CityType.CityMain, pos=0}
        local view = Drequire("game.building.BuildUpgradeViewLua"):create(params)
        PopupViewController:addPopupInView(view)
    else
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("BuildUpgradeView"), "name")
        dict:setObject(CCString:create(self.m_buildingKey), "buildId")
        dict:setObject(CCString:create(tostring(CityType.CityMain)), "cityType")
        dict:setObject(CCString:create(tostring(0)), "pos")
        LuaController:call("openPopViewInLua", dict)
    end
end

function NCBtnsConfigBase:getData()
    return self.m_dataList
end

function NCBtnsConfigBase:hideBtnsView()
    -- 隐藏建筑按钮
    NightCityController:getInstance():trigger(NightCityEvents.HideBuildBtnView)
end

return NCBtnsConfigBase