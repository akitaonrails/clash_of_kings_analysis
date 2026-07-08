DragonPreview_New = class("DragonPreview_New", function()
        return PopupBaseView:create()
    end
)
DragonPreview_New.__index = DragonPreview_New
local Drequire = Drequire
------------------------------------------ DragonPreview_New Start --------------------------------------------

function DragonPreview_New:create(params)
    local view = DragonPreview_New.new()
    Drequire("game.NewDragon.DragonPreview_New_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function DragonPreview_New:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    self:setIsHDPanel(true)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    self.m_baseId = params.baseId
    self.m_itemId = params.itemId
    self.m_fromShare = tonumber(params.fromShare)
    self.m_power = tonumber(params.power)
    self.m_owner = params.owner
    self.m_name = params.name
    self.m_skill = params.skill
    self.m_skillLv = params.skillLv
    self.m_getMethodId = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "egg_id")
    if self.m_getMethodId == "" then
        self.ui.m_getBtn:setVisible(false)
    end
    self.ui.m_descNode:setVisible(false)
    
    self:initDragonModel()
    self:refreshView()
    return true
end

function DragonPreview_New:initDragonModel()

    local packageName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "package_name")
    local json = DragonController:call("getDragonEggJson", packageName)
    local atlas = DragonController:call("getDragonEggAtlas", packageName)
    local dragonEgg = IFSkeletonAnimation:call("create", json, atlas)
    dragonEgg:setScale(1.5)
    dragonEgg:setContentSize(CCSize(2000, 2000))
    dragonEgg:setToSetupPose()
    dragonEgg:setAnimation(0, "daiji", true)
    -- dragonEgg:setPosition(cc.p(self.ui.m_dragon:getContentSize().width / 2, 0))
    dragonEgg:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2+17, 0))
    self.ui.m_dragonNode:addChild(dragonEgg)

    local spr = CCLoadSprite:call("createSprite", "daily-icon_kuang2.png")
    self.ui.m_dragonNode:addChild(spr)
    spr:setPosition(cc.p(dragonEgg:getPositionX() - 17, dragonEgg:getPositionY() + 75))


    -- if self.m_dragon3dModel then
    --     self.m_dragon3dModel:removeFromParent()
    -- end
    -- self.m_dragon3dModel = nil

    -- local actionName = "freeDaiji"
    -- if not IFDDNodeBase:call("IsDownOk", "scroll_bk") then
    --     actionName = "daiji"
    -- end

    -- local modelName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "model")
    -- if modelName == "" then
    --     modelName = "neichenglong"
    -- end
    -- self.m_dragon3dModel = IF3DModelForUI:call("create", modelName, "neichenglong", actionName, self.ui.m_dragonNode:getContentSize().width)
    -- if self.m_dragon3dModel == nil then
    --     return
    -- end

    -- local packageName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "package_name")
    -- local textureName = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "texture")
    -- self.m_dragon3dModel:call("setTexture", DragonController:call("getDragon3DTexture", packageName, textureName))
    -- local rotationAngle = cc.vec3(-10,210,0)   
    -- self.m_dragon3dModel:call("GetModel"):call("setRotation3D", rotationAngle)
    -- self.m_dragon3dModel:call("GetModel"):call("autoTabDefaultAction", true)
    -- self.m_dragon3dModel:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2, 0))
    -- self.ui.m_dragonNode:addChild(self.m_dragon3dModel)

    -- if not IFDDNodeBase:call("IsDownOk", "dragonCave") then
    --     return
    -- end

    MyPrint("ttatatat")

    local bgPath = "dCaveBgNew.png"
    local sf = CCLoadSprite:call("getSF", bgPath)
    if sf ~= nil then
        self.ui.m_dragonBg:initWithSpriteFrame(sf)
        self.ui.m_dragonBg:setContentSize(sf:getOriginalSize())
    end

    -- sf = CCLoadSprite:call("getSF", "dragonShadow.png")
    -- if sf ~= nil then
    --     local shadow = CCLoadSprite:call("createSprite", "dragonShadow.png")
    --     shadow:setPosition(cc.p(self.ui.m_dragonNode:getContentSize().width / 2, 0))
    --     self.ui.m_dragonNode:addChild(shadow, -1)
    -- end
end

function DragonPreview_New:refreshView()
    self.m_skillTbl = {}
    self.m_skillLvTbl = {}
    self.m_nameTbl = {}
    self.m_descTbl = {}
    if self.m_fromShare == 1 then
        self.ui.m_powerText:setString(getLang("164430", CC_CMDITOA(self.m_power)))

        self.m_skillTbl = string.split(self.m_skill, "|")
        self.m_skillLvTbl = string.split(self.m_skillLv, "|")

        if #self.m_skillLvTbl < #self.m_skillTbl then
            for i=#self.m_skillLvTbl,#self.m_skillTbl do
                self.m_skillLvTbl[i] = 1
            end
        end
    else
        self.ui.m_powerText:setString(getLang("164430", "0"))

        local skill = CCCommonUtilsForLua:call("getPropById", self.m_baseId, "skill")
        self.m_skillTbl = string.split(skill, "|")

        for i=1,#self.m_skillTbl do
            local initLevel = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "init_lv"))
            self.m_skillLvTbl[i] = initLevel
        end
    end
    dump(self.m_skillTbl, "DragonPreview_New:refreshView dump m_skillTbl")
    local data = {}
    for i=1,#self.m_skillTbl do
        data[#data +1] = { skillId = self.m_skillTbl[i], rootView = self}
    end
    dump(data, "DragonPreview_New:refreshView dump data")

    self.ui:setTableViewDataSource("m_pTableView36", data)

    if #self.m_skillTbl > 4 then
        self.ui.m_moreNode:setVisible(true)
    end

    for i=1,#self.m_skillTbl do
        local name = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "name")
        self.m_nameTbl[i] = getLang(name)

        local desc = CCCommonUtilsForLua:call("getPropById", self.m_skillTbl[i], "desc_long")
        local descNum = DragonController:getDragonSkillDescValue(self.m_skillTbl[i], tonumber(self.m_skillLvTbl[i]))

        self.m_descTbl[i] = getLang(desc, descNum)
    end
end

function DragonPreview_New:onEnter()
    self = tolua.cast(self, "PopupBaseView")
    local name = ""
    if self.m_fromShare == 1 then
        name = self.m_name
    else
        name = CCCommonUtilsForLua:call("getNameById", self.m_baseId)
    end
    self:call("setTitleName", name)

    registerScriptObserver(self, self.setSkillDesc, "dragonPreviewCell_touched")
end

function DragonPreview_New:onExit()
    unregisterScriptObserver(self, "dragonPreviewCell_touched")
end

function DragonPreview_New:onTouchBegan(x, y)
end

function DragonPreview_New:onTouchMoved(x, y)
end

function DragonPreview_New:onTouchEnded(x, y)
end

function DragonPreview_New:setSkillDesc(ref)
    if ref == nil then
        return
    end
    local skillId = ref:getCString()
    self.m_selectSkillId = skillId
    MyPrint("DragonPreview_New:setSkillDesc skillId is "..tostring(skillId))
    local index = -1
    for i=1,#self.m_skillTbl do
        if skillId == self.m_skillTbl[i] then
            index = i
        end
    end
    if index == -1 or index > #self.m_nameTbl or index > #self.m_descTbl then
        return
    end

    self.ui.m_descNode:setVisible(true)

    self.ui.m_skillNameTxt:setString(self.m_nameTbl[index])
    self.ui.m_skillDescTxt:setString(self.m_descTbl[index])
    self.ui.m_skillUnlockTxt:setString("")
    self.ui.m_skillDescTxt:setPositionY(self.ui.m_skillUnlockTxt:getPositionY());
    local height = self.ui.m_skillDescTxt:getContentSize().height + 2;
    self.ui.m_skillDescLine:setPositionY(self.ui.m_skillDescTxt:getPositionY() + height);
    self.ui.m_skillNameTxt:setPositionY(self.ui.m_skillDescLine:getPositionY() + 22);
    self.ui.m_skillDescBg:setContentSize(CCSize(self.ui.m_skillDescBg:getContentSize().width, height + 50));
end

function DragonPreview_New:onClickGet()
    if CCCommonUtilsForLua:call("getPropById", self.m_baseId, "reputation_condition") == "" then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:addPopupView(ItemGetMethodView:create(self.m_getMethodId))
    else
        CivilizationController:fireCommonEvent("openPrestigeMainView")
    end
end

return DragonPreview_New







