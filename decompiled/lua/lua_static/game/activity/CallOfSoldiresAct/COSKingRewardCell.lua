local COSKingRewardCell = class("COSKingRewardCell",function ( )
    return cc.Layer:create()
end)
--"reward"     = "wood,0,4007129|stone,0,162500|iron,0,591453|food,0,5530898|goods,200208,10|goods,200216,10|goods,200206,10|goods,212069,5000|goods,211508,680|goods,200208,50"
local rewardTypeMarch = {
    wood = RewardTypeConfig.R_WOOD,
    goods = RewardTypeConfig.R_GOODS,
    exp = RewardTypeConfig.R_EXP,
    stone = RewardTypeConfig.R_STONE,
    iron = RewardTypeConfig.R_IRON,
    food = RewardTypeConfig.R_FOOD,
    silver = RewardTypeConfig.R_SILVER,
    yinbi = RewardTypeConfig.R_YINBI,
    sandstone = RewardTypeConfig.R_SANDSTONE,
    carbite = RewardTypeConfig.R_CARBITE,
    marble = RewardTypeConfig.R_MARBLE,
    granite = RewardTypeConfig.R_GRANITE,
    limestone = RewardTypeConfig.R_LIMESTONE,
    equip = RewardTypeConfig.R_EQUIP
}

function COSKingRewardCell:create( )
    local view = COSKingRewardCell.new()
    Drequire("game.activity.CallOfSoldiresAct.COSKingRewardCell_ui"):create(view)
    if view:initView() then
        return view
    end    
end

function COSKingRewardCell:initView()

    return true
end

function COSKingRewardCell:refreshCell(info,idx)
    local rwdInfo = string.split(info,",")
    local rewardType = rwdInfo[1]
    self.itemId = rwdInfo[2]
    self.num = tonumber(rwdInfo[3]) or 0
    self.m_type = rewardTypeMarch[rewardType]
    self:createGoodsIcon()
end

function COSKingRewardCell:createGoodsIcon()
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_nameText:setString("")
    self.ui.m_numText:setString("")
    self.ui.m_numText:setString(CC_CMDITOA(self.num))
    if self.m_type == RewardTypeConfig.R_EQUIP then
        local eInfo = EquipmentController:call("getInstance"):call("getEquipInfoById", self.itemId)
		if (not eInfo) then return end
		local eqName = eInfo:call("getName")
		local eqLevel = eInfo:call("getLevel")
		local eqColor = eInfo:call("getColor")
        local name = getLang(eqName) .. getLang("102203") .. eqLevel
        self.ui.m_nameText:setString(name)        
		local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", eqColor)
		local iconBg = CCLoadSprite:call("createSprite", bgPath)
		CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 55, true)	
		self.ui.m_picNode:addChild(iconBg)

		local picStr = CCCommonUtilsForLua:call("getIcon", tostring(self.itemId))
		local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 45, true)
        self.ui.m_picNode:addChild(icon)
    elseif self.m_type == RewardTypeConfig.R_WOOD or self.m_type == RewardTypeConfig.R_STONE or self.m_type == RewardTypeConfig.R_IRON or self.m_type == RewardTypeConfig.R_FOOD or self.m_type == RewardTypeConfig.R_SILVER or
    self.m_type == RewardTypeConfig.R_YINBI or self.m_type == RewardTypeConfig.R_SANDSTONE or self.m_type == RewardTypeConfig.R_CARBITE or self.m_type == RewardTypeConfig.R_MARBLE or
    self.m_type == RewardTypeConfig.R_GRANITE or self.m_type == RewardTypeConfig.R_LIMESTONE then
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.itemId))
        if tinfo then
            local resName = CCCommonUtilsForLua:call("getResourceNameByType", self.m_type)
            self.ui.m_nameText:setString(resName)
            local color = tinfo:getProperty("color")
            local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
            local iconBg = CCLoadSprite:call("createSprite", bgPath)
            CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 55, true)	
            self.ui.m_picNode:addChild(iconBg)
            local picName = CCCommonUtilsForLua:call("getResourceIconByType", self.m_type)
            local icon = CCLoadSprite:call("createSprite", picName)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 45, true)
            self.ui.m_picNode:addChild(icon)
        end
    elseif self.m_type == RewardTypeConfig.R_GOODS then
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.itemId))
        if tinfo then
            local name = tinfo:call("getName")
            self.ui.m_nameText:setString(name)
            local color = tinfo:getProperty("color")
            local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", color)
            local iconBg = CCLoadSprite:call("createSprite", bgPath)
            CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 55, true)	
            self.ui.m_picNode:addChild(iconBg)

            local picStr = CCCommonUtilsForLua:call("getIcon", tostring(self.itemId))
            local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 45, true)
            self.ui.m_picNode:addChild(icon)
        end
    end
end


return COSKingRewardCell