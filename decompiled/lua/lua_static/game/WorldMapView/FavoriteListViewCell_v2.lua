--[[
    收藏夹Cell-重做
]]

local FavoriteCellV2 = class("FavoriteCellV2", cc.Layer)

function FavoriteCellV2:create()
    local view = FavoriteCellV2.new()
    Drequire("game.WorldMapView.FavoriteListViewCell_v2_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function FavoriteCellV2:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face")
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return self
end

function FavoriteCellV2:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_jumpNode, x, y) and touchInside(self.cellData.tableView, x, y) then
        return true
    end

    return false
end

function FavoriteCellV2:onTouchMoved(x, y)

end

function FavoriteCellV2:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_jumpNode, x, y) then
        -- 点击区域
        self:onJumpPos()
    end
end

function FavoriteCellV2:onEnter()
    registerScriptObserver(self, self.getCheckState, FavoriteListController.MSG_CHECK_BTN_CHANGE)

end

function FavoriteCellV2:onExit()
    unregisterScriptObserver(self, FavoriteListController.MSG_CHECK_BTN_CHANGE)
end

function FavoriteCellV2:getCheckState(ref)
    local state = ref:getValue()
    self:setCheckState(state)
end

function FavoriteCellV2:initData()
    local cellData = self.cellData
    self.ui.m_editBtn:setVisible(not self.cellData.isMark)
    self.ui.m_shareBtn:setVisible(not self.cellData.isMark)
    self.ui.m_editBtnBG:setVisible(not self.cellData.isMark)
    self.ui.m_shareBtnBG:setVisible(not self.cellData.isMark)
    self.ui.m_delBtn:setVisible(not self.cellData.isMark or self.cellData.canDelete)
    self.ui.m_nameLabel:setString(cellData.name)
    local point = nil
    if self.cellData.isMark then
        point = WorldController:call("getPointByIndex", atoi(self.cellData.point))
    else
        point = self.cellData.point
    end

    if self.cellData.serverType == ServerType.SERVER_NORMAL then
        self.ui.m_coorLabel:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_coorLabel:setColor(cc.c3b(147, 147, 147))
    end
    local pos = string.format("K:%d X:%d Y:%d", cellData.serverId, point.x, point.y)
    self.ui.m_coorLabel:setString(pos)
    self.ui.m_select:setVisible(self.cellData.selected)
    self.ui.m_unselect:setVisible(not self.cellData.selected)

    if self.cellData.isMark then
        self:addMarkPic()
    else
        self:addFavoritePic()
    end
end

function FavoriteCellV2:refreshCell(cellInfo, idx)
    --[[
        cellInfo = {
            "cityType"   = 3
            "createTime" = 1585641937263
            "index"      = 721233
            "isNew"      = false
            "name"       = "精鐵礦採集說明 Lv.2"
            "point" = {
                "x" = 632
                "y" = 600
            }
            "resType"    = 211508
            "selected"   = false
            "serverId"   = 8902
            "serverType" = 1
            "type"       = 0
        }
    ]]

    self.cellData = cellInfo

    self:initData()
end

function FavoriteCellV2:setCheckState(state)
    if not state then
        state = false
    end
    self.checkState = state
    local cellData = self.cellData
    if state then
        -- 开始删除模拟
        if cellData.selected then
            self.ui.m_select:setVisible(true)
            self.ui.m_unselect:setVisible(false)
        else
            self.ui.m_select:setVisible(false)
            self.ui.m_unselect:setVisible(true)
        end
    else
        self.ui.m_select:setVisible(false)
        self.ui.m_unselect:setVisible(true)
    end
end

function FavoriteCellV2:addMarkPic()
    self.ui.m_picNode:removeAllChildren()
    local sprite = CCLoadSprite:call("createSprite", "lmbj_icon_0"..self.cellData.type..".png")
    self.ui.m_picNode:addChild(sprite)
end

function FavoriteCellV2:addFavoritePic()
    self.ui.m_picNode:removeAllChildren()
    local cellData = self.cellData
    local pic = "orignal_tile_allpic.png";
    local scale = 1.0
    local addX = 0
    local addY = 0

    if cellData.cityType == 1 then -- 城堡
        pic = "quest_BigCastle_icon1.png"
    elseif cellData.cityType == 3 then -- 木粮铁银刚金
        if cellData.resType == 0 then
            pic = "quest_Sawmill_icon1.png"
        elseif cellData.resType == 1 then
            pic = "quest_Mithril Mine_icon1.png"
        elseif cellData.resType == 2 then
            pic = "quest_Iron Mine_icon1.png"
        elseif cellData.resType == 3 then
            pic = "quest_Farm_icon1.png"
        elseif cellData.resType == 4 then
            pic = "quest_Mithril Mine_icon1.png"
        elseif cellData.resType == 5 then
            pic = "0021.png"
            scale = 0.75
            addY = -15.0
        else
            pic = "orignal_tile_allpic.png";
        end
    elseif cellData.cityType == 6 then    --  遗迹
        pic = "quest_Ruins_icon1.png"
        scale = 0.85 
    elseif cellData.cityType == 9 then    --  怪
        local monsterPic = self:getMonsterPic()
        if not string.isNilOrEmpty(monsterPic) then
            pic = monsterPic
            scale = 0.35
        end
    elseif cellData.cityType == 10 then    -- /王座
        pic = "icon_Allance_head_throne.png"
        scale = 0.7
    elseif cellData.cityType == 12 then    -- /投石机
        pic = "dj_7.png"
        scale = 0.75
        addY = 25
    elseif cellData.cityType == 14 then    -- /联盟堡垒
        pic = "territory_building_lv1.png"
        scale = 0.85
    elseif cellData.cityType == 18 then    -- /联盟资源
        if cellData.resType == 0 then
            pic = "territory_resource_wood.png"
        elseif cellData.resType == 1 then
            pic = "territory_resource_stone.png"
        elseif cellData.resType == 2 then
            pic = "territory_resource_iron.png"
        elseif cellData.resType == 3 then
            pic = "territory_resource_food.png"
        end
    elseif cellData.cityType == 20 then
        pic = "territory_tower0.png"
        scale = 0.75
    elseif cellData.cityType == 21 then -- tile_wareHouse
        pic = "territory_warehouse0.png"
    elseif cellData.cityType == 44 then    -- barbarian
        pic = "barbarian_lv1.png"
        scale = 1.2
    elseif cellData.cityType == KingdomMiracle then   --王国神迹
        pic = "KingdomMiracle_icon.png"
    elseif cellData.cityType == WorldCityType.LuaNewTile then
        if cellData.luaType == WorldCityType.HERO_CHALLENGE_BUILDING then
            pic = "HAT_enter_icon.png"
        else
            pic = "orignal_tile_allpic.png";
        end
    end
    
    local sprite = CCLoadSprite:call("createSprite", pic)
    if not sprite then
        return
    end
    sprite:setScale(scale*0.6)
    self.ui.m_picNode:addChild(sprite)
    sprite:setPosition(cc.p(addX, addY))
end

function FavoriteCellV2:getMonsterPic()
    local pic = ""
    local cityIndex = self.cellData.index
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
	local fieldMonsterInfo = cityInfo:call("getFieldMonsterInfo")
	local monsterId = fieldMonsterInfo:getProperty('monsterId')
    
    if string.isNilOrEmpty(monsterId) then return end
    local minfo = WorldController:call("getMonsterInfoById", monsterId)
	if minfo then
        pic = minfo:call("getStrName")
        pic = pic.."_bust.png"
    end
	return pic
end

function FavoriteCellV2:onUnSelectClick()
    self.cellData.selected = true
    self:setCheckState(true)
    CCSafeNotificationCenter:call("postNotification", "On_DEL_ITEM_SELECT_NOTIFY")
end

function FavoriteCellV2:onSelectClick()
    -- 已选中，取消选中
    self.cellData.selected = false
    self:setCheckState(true)
    CCSafeNotificationCenter:call("postNotification", "On_DEL_ITEM_SELECT_NOTIFY")
end

-- 点击修改
function FavoriteCellV2:onEditClick()
    if self.cellData.isMark then -- 不开放编辑
        -- local dict = CCDictionary:create()
        -- dict:setObject(CCInteger:create(self.cellData.point), "point")
        -- local view = Drequire("game.WorldMapView.AllianceMark.AllianceMarkView"):create(dict)
        -- PopupViewController:call("addPopupView", view)
    else
        local view = AddFavorite:call("create", self.cellData.index, self.cellData.name, self.cellData.type, false)
        PopupViewController:addPopupView(view)
    end
end

function FavoriteCellV2:onDelClick()
    if self.cellData.isMark then
        local function delCallBack()
            require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance():deleteRallyPointById(self.cellData.type)
        end
        YesNoDialog:call("showYesNoFun", getLang("108526"), cc.CallFunc:create(delCallBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
    else
        local function delCallBack()
            self:delFavorite()
        end
        YesNoDialog:call("showYesNoFun", getLang("108526"), cc.CallFunc:create(delCallBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end

function FavoriteCellV2:delFavorite()
    local p = CCArray:create()
    local d = CCArray:create()
    p:addObject(CCInteger:create(self.cellData.index))
    d:addObject(CCInteger:create(self.cellData.serverId))
    FavoriteListController.delItems(p, d)
end

function FavoriteCellV2:onShareClick()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then
        local point = nil
        if self.cellData.isMark then
            point = WorldController:call("getPointByIndex", atoi(self.cellData.point))
        else
            point = self.cellData.point
        end

        local str_info = string.join("", CC_ITOA(point.x), ":", CC_ITOA(point.y))
        local msg = getLang("108808", str_info)

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(msg), "msg")
        dict:setObject(CCString:create(ChatType.CHAT_TYPE_FAVOR_SHARE), "post")
        dict:setObject(CCString:create(""), "sendLocalTime")
        dict:setObject(CCString:create(""), "dialog")
        dict:setObject(CCString:create(str_info), "attachmentId")
        ChatController:call("getInstance"):call("sendAllianceMessageCommand", dict)
    else
        CCCommonUtilsForLua:call("flyText", getLang("111138"))
    end
end

function FavoriteCellV2:onJumpPos()
    if self.cellData.serverType ~= ServerType.SERVER_NORMAL then
		LuaController:flyHint("", "", getLang("10300150"))
        return
    end

    PopupViewController:call("forceClearAll", true)

    local point = nil
    local index = nil
    if self.cellData.isMark then
        index = self.cellData.point
        point = WorldController:call("getPointByIndex", atoi(self.cellData.point))
    else
        index = self.cellData.index
        point = self.cellData.point
    end

    WorldController:call("getInstance"):setProperty("openTargetIndex", index)
    local sceneid = SceneController:call("getCurrentSceneId")
    local scene = WorldMapView:call("instance")
    if sceneid == SCENE_ID_WORLD and scene ~= nil then
        -- 跳转
        scene:call("gotoTilePoint1", point, self.cellData.serverId)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
    end
end

return FavoriteCellV2
