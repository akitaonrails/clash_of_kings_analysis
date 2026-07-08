--[[
    QuickEquipmentMainView_Green
    怀旧服 一键换装 - 配置列表界面
]]

local QuickEquipmentMainView_Green = class("QuickEquipmentMainView_Green",
    function()
        return PopupBaseView:create()
    end
)

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

function QuickEquipmentMainView_Green:create()
    local view = QuickEquipmentMainView_Green.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentMainView_Green_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return
end

function QuickEquipmentMainView_Green:initView()
    
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")

    QuickEquipmentController_v2020.getInstance():initEquipDataV2()
    QuickEquipmentController_v2020.getInstance():initSettingListData()
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_descLabel:setString(getLang("550074"))    -- 550074=你可以在此预设/启动装备、驻守龙的组合
    -- 界面加载等待
    self:checkCanSharePng()

    -- local status = UserSettingController.getUserSettingByKey("world_onekey_change") and 1 or 0
    -- self:updateSwitchBtn(status)
    return true
end

function QuickEquipmentMainView_Green:checkCanSharePng()
    if isShieldShareBtn() then return end
    local gameShareCtl = require("game.gameShare.GameSceneShareController").getInstance()
    local canShare = gameShareCtl:checkCanShareByKey("fast_switch")
    if not canShare then
        return
    end
    self.ui.m_descLabel:setPositionX(-40)
    local params = {
        sceneKey = "fast_switch",
        spriteName = "gameSceneShare_BTN.png",
        buttonSize = cc.size(96,33),
        position = ccp(255,-35)
    }
    gameShareCtl:addShareButtonOnNode(self.ui.m_descLabel:getParent(),params)
end

function QuickEquipmentMainView_Green:initTblView()
    if self.listInfo == nil then
        self.listInfo = {}
    end
    local CustomUtility = Drequire("Editor.CustomUtility")
    CustomUtility:DoRes(307, true)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    local settingList = QuickEquipmentController_v2020.getInstance():getSettingList()
    local groupData = QuickEquipmentController_v2020.getInstance():getGroupData()
    for i = 1, #groupData do
        if settingList[i] and groupData[i] then
            self.listInfo[i] = {}
            self.listInfo[i].lordData = { type = 0 }
            self.listInfo[i].settingConfig = settingList[i]
            self.listInfo[i].cellName = groupData[i].title
        else
            self.listInfo[i] = {}
        end
    end
    self.ui:setTableViewDataSource("m_configList", self.listInfo)
end

-- function QuickEquipmentMainView_Green:onClickSwitchBtn()
--     local status = UserSettingController.getUserSettingByKey("world_onekey_change") and 1 or 0
--     local newStatus = status == 1 and 0 or 1
--     UserSettingController.setUserSettingByKey("world_onekey_change", newStatus)
--     self:updateSwitchBtn(newStatus)
--     if newStatus == 1 then
--         cc.UserDefault:getInstance():setIntegerForKey("QuickSwitchEquipmentDialog_v2020", 0)
--         CCUserDefault:sharedUserDefault():flush()
--     end
-- end

-- function QuickEquipmentMainView_Green:updateSwitchBtn(newStatus)
--     if newStatus == 0 then
--         CCCommonUtilsForLua:setSpriteGray(self.ui.m_2touchBtnBg, true)
--         CCCommonUtilsForLua:setSpriteGray(self.ui.m_2touchBtn1, true)
--         self.ui.m_2touchBtn:setPositionX(-29)
--         self.ui.m_2touchBtn1:setPositionX(-29)
--     else
--         CCCommonUtilsForLua:setSpriteGray(self.ui.m_2touchBtnBg, false)
--         CCCommonUtilsForLua:setSpriteGray(self.ui.m_2touchBtn1, false)
--         self.ui.m_2touchBtn:setPositionX(29)
--         self.ui.m_2touchBtn1:setPositionX(29)
--     end
-- end

function QuickEquipmentMainView_Green:cellSizeForTable(tab, idx)
    if self.listInfo[idx+1] and self.listInfo[idx+1].cellName then
        return 640, 310
    end

    return 600, 300
end

function QuickEquipmentMainView_Green:onEnter()
    self:setTitleName(getLang("9400954"))
    -- 最开始进入界面self.listInfo为空，走协议通知来初始化数据；之后从配置界面回来，self.listInfo不为空，刷新自己的配置数据
    if self.listInfo~=nil then
        self:initTblView()
    end
    registerScriptObserver(self, self.initTblView, 'QuickEquipmentMainView_v2020:initScrollView')
end

function QuickEquipmentMainView_Green:onExit()
    unregisterScriptObserver(self, 'QuickEquipmentMainView_v2020:initScrollView')
end

return QuickEquipmentMainView_Green
