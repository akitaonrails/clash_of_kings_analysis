local MineResourceView = class("MineResourceView", PopupBaseView)

function MineResourceView:create(res)
    local view = MineResourceView.new(res)
    Drequire("game.alliance.MineResourceView_ui"):create(view, 1)
    view:initView()
    return view
end

function MineResourceView:ctor(res)
    self.res = res
    self.showRes = {}
    self.except = -1
end

function MineResourceView:initView()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_pic = playerInfo:getProperty("pic")
    local info_picVer = playerInfo:getProperty("picVer")
    local info_uid = playerInfo:getProperty("uid")
    local picName = info_pic .. ".png"
    local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 100, false)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(pic)

    if CCCommonUtilsForLua:call("isUseCustomPic", info_picVer) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", info_uid, info_picVer), 1.0, 100, true)
    end

    self.ui.m_titleTxt:setString(getLang("134121"))
    self.ui.m_mainTitle:setString(getLang("134117"))
    self.ui.m_subTitle:setString(getLang("134118"))
    self.ui.m_tipBtn:setVisible(false)

    for resType, value in ipairs4ScatteredT(self.res or {}) do
        table.insert(self.showRes, {["resType"] = atoi(resType)} )
    end

    local resIds = AllianceManager:call("getAllToolResIdsForLua")
    for _, itemId in ipairs(resIds) do
        table.insert(self.showRes, {["itemId"] = itemId} )
    end

    table.insert(self.showRes, {["honor"] = 1})

    local resource25 = CCCommonUtilsForLua:call("isFunOpenByKey", "alliance_building_resource25")
    if not resource25 then self.except = WorldResourceType.Limestone end
end

function MineResourceView:getMineResource()
    self.showData = {}

    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    for index, res in ipairs(self.showRes) do
        if res.resType and res.resType ~= self.except then
            if res.resType == WorldResourceType.Sandstone then
                self.showRes[index].num  = resourceInfo:getProperty("sandstone")
            elseif res.resType == WorldResourceType.Carbite then
                self.showRes[index].num  = resourceInfo:getProperty("carbite")
            elseif res.resType == WorldResourceType.Marble then
                self.showRes[index].num  = resourceInfo:getProperty("marble")
            elseif res.resType == WorldResourceType.Granite then
                self.showRes[index].num = resourceInfo:getProperty("granite")
            elseif res.resType == WorldResourceType.Limestone then
                self.showRes[index].num = resourceInfo:getProperty("limestone")
            else
                self.showRes[index].num = CCCommonUtilsForLua:call("getCurResourceByType", res.resType)
            end
            self.showRes[index].icon = CCCommonUtilsForLua:call("getResourceIconByType", res.resType)
            self.showRes[index].name = CCCommonUtilsForLua:call("getResourceNameByType", res.resType)

            if res.resType >= WorldResourceType.Sandstone then
                table.insert(self.showData, self.showRes[index])
            end
        elseif res.honor then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local allianceInfo = playerInfo:getProperty("allianceInfo")
            self.showRes[index].num = allianceInfo:getProperty("accPoint")
            self.showRes[index].icon = "Contribution_icon.png"
            self.showRes[index].name = getLang("115810")
            table.insert(self.showData, self.showRes[index])
        elseif res.itemId then
            local tinfo = ToolController:call("getToolInfoForLua", res.itemId)
            if tinfo then
                self.showRes[index].num = tinfo:call("getCNT")
                self.showRes[index].icon = tinfo:getProperty("icon") .. ".png"
                self.showRes[index].name = tinfo:call("getName")
            else
                self.showRes[index].num = 0
            end
            table.insert(self.showData, self.showRes[index])
        end
    end
end

function MineResourceView:showResource()
    self.ui.m_resourceNode:removeAllChildren()

    local index = 0
    for _, res in ipairs4ScatteredT(self.showRes) do
        if (res.resType and res.resType ~= self.except and res.resType > WorldResourceType.Gold) or res.itemId then
            index = index + 1
            
            local t = (index % 4) - 1
            if t < 0 then t = 3 end
            local x = t * 120 - 24
            local y = 100.0 - math.floor((index - 1) / 4) * 50 - 25
            local iconSp = CCLoadSprite:createSprite(res.icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
            CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 48, false)
            iconSp:setPosition(x, y)
            self.ui.m_resourceNode:addChild(iconSp)

            local numTxt = cc.Label:createWithSystemFont(CC_ITOA_K(atoi(res.num)), "Helvetica", 22, cc.size(0.0,0))
            numTxt:setPosition(x + 27, y)
            numTxt:setAnchorPoint(ccp(0, 0.5))
            numTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            numTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
            numTxt:setColor(cc.c3b(236, 220, 170))
            self.ui.m_resourceNode:addChild(numTxt) 
        end
    end

    self.ui:setTableViewDataSource("m_listView", self.showData)
end

function MineResourceView:onEnter()
    UIComponent:call("showPopupView", 1)
    local function callback() 
        self:getMineResource()
        self:showResource()
    end
    callback()
    registerScriptObserver(self, callback, PAYMENT_COMMAND_RETURN)
end

function MineResourceView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

return MineResourceView