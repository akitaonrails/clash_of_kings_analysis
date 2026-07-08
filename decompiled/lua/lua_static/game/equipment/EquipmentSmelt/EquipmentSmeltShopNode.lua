--[[
	EquipmentSmeltShopNode
    装备熔炼-商城节点
    部分逻辑复用世界争霸商城
]]

local RacingExchangeStoreNode = Drequire("game.tournament.RacingExchangeStoreNode")
local EquipmentSmeltShopImpl = class("EquipmentSmeltShopImpl", RacingExchangeStoreNode)
local EquipmentSmeltShopCell = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopCell")

local EquipmentSmeltShopNode = class("EquipmentSmeltShopNode", cc.Layer)
EquipmentSmeltShopNode.CellClass = EquipmentSmeltShopCell

function EquipmentSmeltShopNode:create(size)
    local node = EquipmentSmeltShopNode.new()
    Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltShopNode_ui"):create(node, 0, size)
    if node:initNode() then
        return node
    end
end

function EquipmentSmeltShopNode:ctor()
    
end

function EquipmentSmeltShopNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    
    self.m_shopMgrIns = self:getShopMgrIns()
    registerTouchHandler(self)

    local size = self.ui.m_content:getContentSize()
    local shopNode = EquipmentSmeltShopImpl:create(size, self.m_shopMgrIns, self:getCellClass())
    shopNode:setParentView(self)
    self.ui.m_content:addChild(shopNode,-1)
    self.ui.m_shopNode = shopNode
    shopNode.m_parentIns = self

    self.ui.m_addBtn:addHandleOfControlEvent(handler(self,self.onAddClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.ui.m_numRoot, 6, 640, 2)

    self.ui.m_juanSpr:setVisible( false )
    self.ui.m_addBtn:setVisible( false )
    self:trySetIconAndNum()
    
    return true
end

function EquipmentSmeltShopNode:onEnter()
    self.m_shopMgrIns:getSellItem(118)
    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function EquipmentSmeltShopNode:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function EquipmentSmeltShopNode:getShopMgrIns()
    return require("game.equipment.EquipmentSmelt.EquipmentSmeltShopController").getInstance()
end

function EquipmentSmeltShopNode:getCellClass()
    return nil
end

-- 界面顶部单独显示的内容
function EquipmentSmeltShopNode:setAdImage()
    local picName = "angel_ad_img.png"
    local spr = CCLoadSprite:call("getSF", picName)
    if spr then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5,0)
        self.ui.m_showPicNode:addChild(spr)
    else
        spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        spr:setAnchorPoint(0.5,0)
        spr:setScaleY(0.84)
        self.ui.m_showPicNode:addChild(spr)
    end
end

function EquipmentSmeltShopNode:addFaceInfo(face_info)
    -- face_info =  "Wings_nature2_face,-80,80,0.5"
    self.ui.m_animShow:removeAllChildren()
    if face_info and face_info ~= "" then
        local tbl = string.split(face_info, ",")
        if tbl[1] ~= "" then
            local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
            self.ui.m_animShow:addChild(avatarShow)
            if tbl[2] then
                avatarShow:setPositionX(tonumber(tbl[2]))
            end
            if tbl[3] then
                avatarShow:setPositionY(tonumber(tbl[3]))
            end
            if tbl[4] then
                avatarShow:setScale(tonumber(tbl[4]))
            end
        end
    end
end

function EquipmentSmeltShopNode:trySetIconAndNum()
    local function callback()
        self.m_retryCnt = (self.m_retryCnt or 0) + 1
        local shopIns = self.ui.m_shopNode:getShopCtrl()
        local t_icon = shopIns:getCurrenceIcon()
        local t_count = shopIns:getCurrenceCount()

        if t_icon and t_count then
            self.ui.m_juanSpr:setVisible( true )
            self.ui.m_addBtn:setVisible( true )
            self:setCurrencyIcon()
            self:refreshCurrence()
        elseif self.m_retryCnt < 3 then
            self:trySetIconAndNum()
        end
    end

    self:runAction(utils.getDelayAction(0.2, callback))
end

function EquipmentSmeltShopNode:setCurrencyIcon()
	local currId = self.ui.m_shopNode:getShopCtrl():getCurrenceIcon()
	utils.resetItemIcon(self.ui.m_juanSpr,currId)
end

function EquipmentSmeltShopNode:onHelpClick()
	
end

function EquipmentSmeltShopNode:onAddClick()
	self.ui.m_shopNode:getShopCtrl():showItemGetMethodView()
end

function EquipmentSmeltShopNode:onCleanup()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function EquipmentSmeltShopNode:refreshCurrence()
	local t_count = self.ui.m_shopNode:getShopCtrl():getCurrenceCount()
	self.ui.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	self.m_adaptCenterCp:refreshLayout()
end

-- 界面顶部单独显示的数据和回调
function EquipmentSmeltShopNode:setSpecialInfo()
    self:setAdImage()
    self.ui.m_specialNode:setVisible(false)
end

function EquipmentSmeltShopNode:getSpecialItem()
    if self.m_specialInfo then
        return self.m_specialInfo
    end

    local shopTbl = self.m_shopMgrIns:getShopItemInfo()
    for _, value in ipairs(shopTbl) do
        local type = atoi(CCCommonUtilsForLua:getPropByIdGroup("wcb_mall", value.m_info.targetId, "extraType"))
        if type > 0 or value.m_info.targetId == "52001581" then
            local propDict = CCCommonUtilsForLua:getPropDictByIdGroup("wcb_mall", value.m_info.targetId)
            self.m_specialInfo = value
            self.m_specialInfo.extraType = type
            self.m_specialInfo.extraParam = propDict.extraParam
            self.m_specialInfo.specialBG = propDict.specialBG
            return self.m_specialInfo
        end
    end
end

function EquipmentSmeltShopNode:getCurrencyIcon()
	local icon = self.m_shopMgrIns:getCurrenceIcon()
	return icon
end

function EquipmentSmeltShopNode:checkBuyCondition()
    local price = tonumber(self.m_specialInfo:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function EquipmentSmeltShopNode:getNowHave()
    return self.m_shopMgrIns:getCurrenceCount()
end

function EquipmentSmeltShopNode:onBuyButtonClick()
    if not self.m_specialInfo then
        return
    end

    local shopData = self.m_specialInfo

    local price = tonumber(shopData:getItemSellPrice())
    local count = self.getNowHave and self:getNowHave() or 0
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = shopData:getBuyItemId()
    local maxNum = shopData:getBuyCount()
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    params.messagePosted = self.messagePosted
    params.singlePoint = price
    params.moneyIcon = self.getCurrencyIcon and self:getCurrencyIcon() or 'blankFrame.png'
    params.id = shopData:getShopTargetId()
    params.hasNum = count

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)
end




--[[
    EquipmentSmeltShopImpl
    商城列表部分
]]
function EquipmentSmeltShopImpl:create(viewSize, mgrIns, tCellCls)
    EquipmentSmeltShopImpl.s_mgrIns = mgrIns
    EquipmentSmeltShopImpl.s_cellClass = tCellCls
    local node = EquipmentSmeltShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function EquipmentSmeltShopImpl:setParentView(parentView)
    self.m_parentView = parentView
end

function EquipmentSmeltShopImpl:getShopCtrl()
	local tIns = self.m_curIns
	if not tIns then
		tIns = EquipmentSmeltShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function EquipmentSmeltShopImpl:gridAtIndex(tabView, idx)
	if idx >= #self.itemData then return end

	local cell = tabView:dequeueGrid()

	if cell then
        cell:refreshCell(self.itemData[idx + 1], idx)
	else
        cell = self:getCellClass():create(self:getShopCtrl())
        cell:refreshCell(self.itemData[idx + 1], idx)
	end

	return cell
end

function EquipmentSmeltShopImpl:getCellClass()
    return EquipmentSmeltShopImpl.s_cellClass or EquipmentSmeltShopCell
end

function EquipmentSmeltShopImpl:updateNode()
    RacingExchangeStoreNode.updateNode(self)
    if self.m_parentView then
        self.m_parentView:setSpecialInfo()
    end
    local _ = self.m_parentIns and self.m_parentIns:trySetIconAndNum()
end


return EquipmentSmeltShopNode