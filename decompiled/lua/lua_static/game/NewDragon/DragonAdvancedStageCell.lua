--[[
	龙进阶面板所需资源单元格
	2018.5.14	Awen
--]]


local DragonAdvancedStageCell = class("DragonAdvancedStageCell", function()
    return cc.Layer:create()
end)
DragonAdvancedStageCell.__index = DragonAdvancedStageCell

function DragonAdvancedStageCell:create(idx)
    Dprint('DragonAdvancedStageCell:create', idx)
    local ret = DragonAdvancedStageCell.new()
    Drequire("game.NewDragon.DragonAdvancedStageCell_ui"):create(ret, 0)
    return ret
end

function DragonAdvancedStageCell:refreshCell(info , idx)
    Dprint('DragonAdvancedStageCell:refreshCell. idx='..idx)

    local picBg = nil
    local pic = nil
    local ownCount = 0
    local needCount = tonumber(info.count)
    self.isBaseRes = info.isRes
    self.itemid = info.id
    if self.isBaseRes then  --是否基础资源
        local resType = tonumber(info.id)
        picBg = CCCommonUtilsForLua:call("getToolBgByColor", 4)
        pic = CCCommonUtilsForLua:call('getResourceIconByType', resType)

        if resType == WorldResourceType.Wood then
            self.ui.m_nameLabel:setString(getLang('150827'))    --150827=木材
            ownCount = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalWood")
        elseif resType == WorldResourceType.Stone then
            self.ui.m_nameLabel:setString(getLang('150829'))    --150829=秘银
            ownCount = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalStone")
        elseif resType == WorldResourceType.Iron then
            self.ui.m_nameLabel:setString(getLang('150828'))    --150828=铁矿
            ownCount = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalIron")
        elseif resType == WorldResourceType.Food then
            self.ui.m_nameLabel:setString(getLang('150826'))    --150826=粮食
            ownCount = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalFood")
        end
    else
        local color = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(info.id), "color"))
        picBg = CCCommonUtilsForLua:call("getToolBgByColor", color)
    	pic = CCCommonUtilsForLua:call("getIcon", tostring(info.id))
        -- 名称
        self.ui.m_nameLabel:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(info.id), "name")))

        -- 数量
        local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(info.id))
    	ownCount = toolInfo:call("getCNT")
    end

    -- 图标底色
    if picBg then
        local spr = CCLoadSprite:call("createSprite", picBg)
        if spr then
            CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 40)
            self.ui.m_iconNode:addChild(spr)
        end
    end
    -- 图标
    if pic then
        local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        if spr then
            CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 40)
            self.ui.m_iconNode:addChild(spr)
        end
    end
    -- 数字比例：拥有的/需要的
    self.ui.m_numLabel:setString(getLang("102173", CC_ITOA_K(ownCount), CC_ITOA_K(needCount)))

    local isEnough = tonumber(ownCount) >= tonumber(needCount)
    self.ui.m_yesSprite:setVisible(isEnough)
    self.ui.m_moreButton:setVisible(not isEnough)
    if isEnough then
        self.ui.m_numLabel:setColor(cc.c3b(132,233,170))
    else
        self.ui.m_numLabel:setColor(cc.c3b(128,128,128))
        CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_moreButton, getLang("102153"))     --102153=获得更多
        CCSafeNotificationCenter:call("postNotification", "DragonAdvancedStageViewDisableButton")
    end
end

function DragonAdvancedStageCell:onMoreButtonClick(  )
    Dprint('DragonAdvancedStageCell:onMoreButtonClick')
	if self.ui.m_moreButton:isVisible() then
        CCSafeNotificationCenter:call("postNotification", "DragonAdvancedStageViewClose")
		if self.isBaseRes then
            local view = Drequire("game.CommonPopup.UseResToolView"):create(tonumber(self.itemid))
            PopupViewController:addPopupInView(view)
        else
			local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.itemid))
		end
	end
end


return DragonAdvancedStageCell