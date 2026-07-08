local AllianceResourceCell = class("AllianceResourceCell", cc.Layer)

function AllianceResourceCell:create()
    local cell = AllianceResourceCell.new()
    Drequire("game.alliance.AllianceResourceCell_ui"):create(cell, 0)
    return cell
end

function AllianceResourceCell:ctor()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function AllianceResourceCell:refreshCell(info, idx)
    self.info = info

    if self.info.dataType == "warehouse" then
        if not self.info.hasBuild or not self.info.canDonate then
            self.ui.m_failNode:setVisible(true)
            self.ui.m_gotoBtn:setEnabled(false)

            local failTitle = self:getFailTitle()
            self.ui.m_failTitle:setString(failTitle)
        else
            self.ui.m_failNode:setVisible(false)
            self.ui.m_gotoBtn:setEnabled(true)
        end  
        
        self:showResource()
        self.ui.m_picBg:setVisible(false)

        local pic = CCLoadSprite:call("createSprite", "territory_warehouse0.png")
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 136, false)
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_picNode:addChild(pic)
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local info_pic = playerInfo:getProperty("pic")
        local info_picVer = playerInfo:getProperty("picVer")
        local info_uid = playerInfo:getProperty("uid")
        local picName = info_pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 88, false)
        self.ui.m_picNode:removeAllChildren()
        self.ui.m_picNode:addChild(pic)

        if CCCommonUtilsForLua:call("isUseCustomPic", info_picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", info_uid, info_picVer), 1.0, 88, true)
        end

        self.ui.m_picBg:setVisible(true)
        self.ui.m_gotoBtn:setEnabled(true)
    end

    self.ui.m_mainTitle:setString(getLang(self.info.mainTitle))
    self.ui.m_subTitle:setString(getLang(self.info.subTitle))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang(self.info.btnTitle))
end

function AllianceResourceCell:getFailTitle()
    if self.info.hasBuild == false then
        return getLang("134113")
    elseif self.info.canDonate == false then
        if self.info.stat == AAreaState.Astate_Building then
            return getLang("134112", getLang("115305"))
        elseif self.info.stat == AAreaState.Astate_BeforeBuild then
            return getLang("134112", getLang("115306"))
        elseif self.info.stat == AAreaState.Astate_Damaged then
            return getLang("134112", getLang("115309"))
        elseif self.info.stat == AAreaState.Astate_FixIng then
            return getLang("134112", getLang("115310"))
        elseif self.info.stat == AAreaState.Astate_Destroy then
            return getLang("134112", getLang("115311"))
        else
            return getLang("134113")
        end 
    end
end

function AllianceResourceCell:onEnter()
    if self.info.dataType == "mine" then
        self:getMineResource()
        self:showResource()
    end
end

function AllianceResourceCell:showResource()
    self.ui.m_resourceNode:removeAllChildren()

    local index = 0
    local except = -1
    local resource25 = CCCommonUtilsForLua:call("isFunOpenByKey", "alliance_building_resource25")
    if not resource25 then except = WorldResourceType.Limestone end
    
    local showData = {}



    for resType, num in ipairs4ScatteredT(self.info.res or {}) do
        local show = (atoi(resType) ~= except)
        if self.info.dataType == "mine" and atoi(resType) < WorldResourceType.Gold then show = false end
        if show then
            local icon = CCCommonUtilsForLua:call("getResourceIconByType", atoi(resType))
            table.insert(showData, { ["icon"] = icon, ["num"] = atoi(num)})
        end
    end

    if self.info.dataType == "mine" then
        local resIds = AllianceManager:call("getAllToolResIdsForLua")
        for _, itemId in ipairs(resIds) do
            local tinfo = ToolController:call("getToolInfoForLua", itemId)
            if tinfo then
                local num = tinfo:call("getCNT")
                local icon = tinfo:getProperty("icon") .. ".png"
                table.insert(showData, { ["icon"] = icon, ["num"] = atoi(num)})
            end
        end
    end

    for _, data in ipairs(showData) do
        index = index + 1
            
        local t = (index % 3) - 1
        if t < 0 then t = 2 end
        local x = t * 170 + 24
        local y = 210 - math.floor((index - 1) / 3) * 70 - 35

        local bg = CCLoadSprite:createSprite("BG_yingxiongpinzhikuang_bai.png")
        bg:setScale(0.7)
        bg:setPosition(x, y)
        self.ui.m_resourceNode:addChild(bg)

        
        local iconSp = CCLoadSprite:createSprite(data.icon, CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 48, false)
        iconSp:setPosition(x, y)
        self.ui.m_resourceNode:addChild(iconSp)

        local numTxt = cc.Label:createWithSystemFont(CC_ITOA_K(data.num), "Helvetica", 22, cc.size(0.0,0))
        numTxt:setPosition(x + 40, y)
        numTxt:setAnchorPoint(ccp(0, 0.5))
        numTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        numTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
        numTxt:setColor(cc.c3b(236, 220, 170))
        self.ui.m_resourceNode:addChild(numTxt) 
    end
end

function AllianceResourceCell:onExit()

end

function AllianceResourceCell:getMineResource()
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    for resType, _ in ipairs4ScatteredT(self.info.res or {}) do
        if atoi(resType) == WorldResourceType.Sandstone then
            self.info.res[resType] = resourceInfo:getProperty("sandstone")
        elseif atoi(resType) == WorldResourceType.Carbite then
            self.info.res[resType] = resourceInfo:getProperty("carbite")
        elseif atoi(resType) == WorldResourceType.Marble then
            self.info.res[resType] = resourceInfo:getProperty("marble")
        elseif atoi(resType) == WorldResourceType.Granite then
            self.info.res[resType] = resourceInfo:getProperty("granite")
        elseif atoi(resType) == WorldResourceType.Limestone then
            self.info.res[resType] = resourceInfo:getProperty("limestone")
        else
            self.info.res[resType] = CCCommonUtilsForLua:call("getCurResourceByType", atoi(resType))
        end
    end
end

function AllianceResourceCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AllianceResourceCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    if self.info.dataType == "warehouse" then
        if self.info.hasBuild == false then
            GlobalData:call("shared"):setProperty("alliance_territory_index", 4)

            local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
            local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
            local isInTheWorld = true
            if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
                isInTheWorld = false
            end

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceTerritoryView"), "name")
            dict:setObject(CCString:create(tostring(selfIndex)), "index")
            dict:setObject(CCString:create(tostring(isInTheWorld)), "isInTheWorld")
            LuaController:call("openPopViewInLua", dict)
        elseif self.info.canDonate == false then
            local point = WorldController:call("getPointByIndex", self.info.pointId)
            if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                WorldMapView:call("gotoTilePoint", point)
            else
                SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.info.pointId)
            end
            PopupViewController:call("forceClearAll", true)
        end
    end
end

function AllianceResourceCell:onClickGoto()
    if self.info.dataType == "warehouse" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("AllianceTerritoryDonateView"), "name")
        dict:setObject(CCString:create(tostring(self.info.pointId)), "index")
        LuaController:call("openPopViewInLua", dict)
    elseif self.info.dataType == "mine" then
        local view = Drequire("game.CommonPopup.UseResToolView"):create(WorldResourceType.Sandstone)
        PopupViewController:addPopupInView(view)
    end
end

return AllianceResourceCell
