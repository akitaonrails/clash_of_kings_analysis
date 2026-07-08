local QuickEquipmentMainView_v2 = class("QuickEquipmentMainView_v2",
    function()
        return PopupBaseView:create()
    end
)

function QuickEquipmentMainView_v2:create()
    MyPrint("QuickEquipmentMainView_v2:create ~~~~~~~~~~~~~~")
    local view = QuickEquipmentMainView_v2.new()
    Drequire("game.QuickEquipment.QuickEquipment_v2.QuickEquipmentMainView_v2_ui"):create(view, 0)
    if view:initView() then
        return view
    end
    return
end

function QuickEquipmentMainView_v2:initView()
    if CCCommonUtilsForLua:isFunOpenByKey("quick_equip_optimize") then
        QuickEquipmentController.getInstance():initEquipDataV2()
    end
    QuickEquipmentController:initSettingListData()
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.ui.m_descLabel:setString(getLang("550074"))    -- 550074=你可以在此预设/启动装备、驻守龙的组合
    -- 界面加载等待
    -- self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_contentNode)
    self:checkCanSharePng()
    return true
end

function QuickEquipmentMainView_v2:checkCanSharePng()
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

function QuickEquipmentMainView_v2:initTblView()
    if self.listInfo == nil then
        self.listInfo = {}
    end
    local CustomUtility = Drequire("Editor.CustomUtility")
    CustomUtility:DoRes(307, true)
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    local settingData = QuickEquipmentController.getInstance():getSettingList()
    -- dump(settingData, "settingData is ~~~~~~~~~~~", 10)
    local groupData = QuickEquipmentController.getInstance():getGroupData()
    -- dump(groupData, "groupData is ~~~~~~~~~~~", 10)
    for i=1,6 do
        if settingData[i]~=nil and groupData[i]~=nil then
            self.listInfo[i] = {}
            self.listInfo[i].lordData = {}
            for _, lordData in pairs(settingData[i]) do
                -- 增加判断，新的一键换装开后，只操作领主换装，废弃英雄换装
                -- 之前的BUG，没加ID判断，直接取到配置数组最后一个元素。
                -- SettingListPlayerId这个ID特殊指向领主换装的配置，以前用有英雄换装时用的heroId
                if lordData~=nil and lordData.id == SettingListPlayerId then
                    self.listInfo[i].lordData = lordData
                end
            end
            -- 这里面的type字段后端传的是代表配置页，但后续页面type用来判断是领主还是英雄，4.29版只要领主，这里暂时强行改为领主type=0
            if QuickEquipmentController.getInstance():getUserOneKeyChangeSetting() then
                self.listInfo[i].lordData.type = 0
            end
            self.listInfo[i].cellName = groupData[i].title
        else
            self.listInfo[i] = {}
        end
    end
    -- dump(self.listInfo, "self.listInfo is ~~~~~~~~~~~", 10)
    self.ui:setTableViewDataSource("m_configList", self.listInfo)
end

function QuickEquipmentMainView_v2:onEnter()
    self:setTitleName(getLang("9400954"))
    -- 最开始进入界面self.listInfo为空，走协议通知来初始化数据；之后从配置界面回来，self.listInfo不为空，刷新自己的配置数据
    if self.listInfo~=nil then
        self:initTblView()
    end
    registerScriptObserver(self, self.initTblView, 'QuickEquipmentMainView:initScrollView')
end

function QuickEquipmentMainView_v2:onExit()
    unregisterScriptObserver(self, 'QuickEquipmentMainView:initScrollView')
end

return QuickEquipmentMainView_v2