--[[
    WorldCraftShopNode
    世界争霸商城
    部分逻辑复用 RacingExchangeStoreNode，参考 BlackFriday2019Shop
]]

local RacingExchangeStoreNode = Drequire("game.tournament.RacingExchangeStoreNode")
local WorldCraftShopImpl = class("WorldCraftShopImpl", RacingExchangeStoreNode)
local WorldCraftShopCell = Drequire("game.worldCraft.match.WorldCraftShopCell")

local WorldCraftShopNode = class("WorldCraftShopNode", cc.Layer)
WorldCraftShopNode.CellClass = WorldCraftShopCell

function WorldCraftShopNode:create(size)
    local node = WorldCraftShopNode.new()
    Drequire("game.worldCraft.match.WorldCraftShopNode_ui"):create(node, 0, size)
    if node:initNode() then
        return node
    end
end

function WorldCraftShopNode:ctor()
    self.quizCtrl = require("game.worldCraft.match.WorldCraftQuizController").getInstance()
end

function WorldCraftShopNode:initNode()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    
    self.m_shopMgrIns = self:getShopMgrIns()
    -- self.m_shopMgrIns:getSellItem(113)
    registerTouchHandler(self)

    local size = self.ui.m_content:getContentSize()
    local shopNode = WorldCraftShopImpl:create(size, self.m_shopMgrIns, self:getCellClass())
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

function WorldCraftShopNode:onEnter()
    self.m_shopMgrIns:getSellItem(113)
    registerScriptObserver(self, self.refreshCurrence, MSG_TOOL_CHANGE)
end

function WorldCraftShopNode:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function WorldCraftShopNode:getShopMgrIns()
    return require("game.worldCraft.match.WorldCraftShopController").getInstance()
end

function WorldCraftShopNode:getCellClass()
    return nil
end

-- 界面顶部单独显示的内容
function WorldCraftShopNode:setAdImage()
    local picName = self.m_specialInfo and self.m_specialInfo.specialBG or "craft_shop_city_bg.png"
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

function WorldCraftShopNode:addFaceInfo(face_info)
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

function WorldCraftShopNode:trySetIconAndNum()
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

function WorldCraftShopNode:setCurrencyIcon()
	local currId = self.ui.m_shopNode:getShopCtrl():getCurrenceIcon()
	utils.resetItemIcon(self.ui.m_juanSpr,currId)
end

function WorldCraftShopNode:onHelpClick()
	
end

function WorldCraftShopNode:onAddClick()
	self.ui.m_shopNode:getShopCtrl():showItemGetMethodView()
end

function WorldCraftShopNode:onCleanup()
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function WorldCraftShopNode:refreshCurrence()
	local t_count = self.ui.m_shopNode:getShopCtrl():getCurrenceCount()
	self.ui.m_juantxt:setString('x' .. CC_CMDITOA(t_count))
	self.m_adaptCenterCp:refreshLayout()
end

-- 界面顶部单独显示的数据和回调
function WorldCraftShopNode:setSpecialInfo()
    self.m_specialInfo = self:getSpecialItem()
    self:setAdImage()
    if not self.m_specialInfo then
        self.ui.m_specialNode:setVisible(false)
        return
    end

    self.ui.m_specialNode:setVisible(true)
    self:addFaceInfo(self.m_specialInfo.extraParam)
    local createDataItemType = 0

    local itemId = self.m_specialInfo:getBuyItemId()
    if self.m_specialInfo.m_info.itemType == 2 then
        createDataItemType = 1
    elseif self.m_specialInfo.m_info.itemType == 3 then
        createDataItemType = 2
    end
    -- 显示图标（带tip）
    local itemData = {
        type = createDataItemType,
        itemId = itemId,
        num = 1
    }

    LibaoCommonFunc.createDataItemTouchNode({
                itemData = itemData,
                iconNode = self.ui.m_iconNode,
                iconSize = 70,
                numLabel = nil,
                beTouch = true,   --默认可以触摸
                touchParentNode = self:getParent(),
            })

    -- 显示购买按钮的状态
    local canBuyNum = self.m_specialInfo:getAllCanBuyNum()
    local hasBuyNum = self.m_specialInfo:getHasBuyNum()
    local conditionOk = self:checkBuyCondition()
    if canBuyNum > 0 and hasBuyNum >= canBuyNum then
        self.ui.m_buyButton:setEnabled(false)
    else
        self.ui.m_buyButton:setEnabled(conditionOk)
    end

    -- 显示购买数量信息
    if canBuyNum > 0 then
        self.ui.m_numNode:setVisible(true)
        self.ui.m_lLabel:setString(hasBuyNum)
        self.ui.m_rLabel:setString(canBuyNum)
        self.ui.m_lineLabel:setString('/')
    else
        self.ui.m_numNode:setVisible(false)
    end

    if self.m_specialInfo:checkBeHot() then
        self.ui.m_hotSprite:setVisible(true)
    else
        self.ui.m_hotSprite:setVisible(false)
    end

    -- 显示消耗道具图标
    local comumeItemID = self.m_specialInfo:getCurrencyId()
    if tonumber(comumeItemID) > 0 then
        local pic = CCCommonUtilsForLua:call("getIcon", tostring(comumeItemID))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 36, true)
        self.ui.m_itemNode1:addChild(icon)

        self.ui.m_itemNumLabel:setString('X' .. self.m_specialInfo:getItemSellPrice())
    end
    --子类展示其他信息
    self:showOther()
end

function WorldCraftShopNode:getSpecialItem()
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

function WorldCraftShopNode:showOther()
	-- cellSuper.showOther(self)

	local shopData = self.m_specialInfo
	local itemId = shopData.m_info.itemId
	local mgrIns = self.m_shopMgrIns
	local ld_data = mgrIns:getLocalData()

	self.ui.m_hotnode2:setVisible(true)
	local perNum = ld_data and ld_data[itemId] and ld_data[itemId].percent ~= '0' and (ld_data[itemId].percent .. "%") or getLang("101224")
	self.ui.m_hotTxt:setString(perNum)

	utils.resetItemIcon(self.m_currencyIcon, self.m_shopMgrIns:getCurrenceIcon())
	
	local max = tonumber(shopData.m_info.buyTimes or '1')
	local cur = math.min(tonumber(shopData.m_info.alreadyBuyTimes),max)
	local lt = max - cur

	self.ui.m_numNode:setVisible(true)
    self.ui.m_lLabel:setString(tostring(cur))
    self.ui.m_rLabel:setString(tostring(max))
    self.ui.m_lineLabel:setString('/')

    self.ui.m_buyButton:setEnabled(lt > 0)

    self.ui.m_nameLabel:setVisible(false)
    self.ui.m_nameLabel2:setString(self.ui.m_nameLabel:getString())
end

function WorldCraftShopNode:getCurrencyIcon()
	local icon = self.m_shopMgrIns:getCurrenceIcon()
	return icon
end

function WorldCraftShopNode:checkBuyCondition()
    local price = tonumber(self.m_specialInfo:getItemSellPrice())
    local count = self:getNowHave()
    return count >= price
end

function WorldCraftShopNode:getNowHave()
    return self.m_shopMgrIns:getCurrenceCount()
end

function WorldCraftShopNode:onBuyButtonClick()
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
    WorldCraftShopImpl
    商城列表部分
]]
function WorldCraftShopImpl:create(viewSize, mgrIns, tCellCls)
    WorldCraftShopImpl.s_mgrIns = mgrIns
    WorldCraftShopImpl.s_cellClass = tCellCls
    local node = WorldCraftShopImpl.new(viewSize)
    if node:initNode() then
    	return node 
    end
end

function WorldCraftShopImpl:setParentView(parentView)
    self.m_parentView = parentView
end

function WorldCraftShopImpl:getShopCtrl()
	local tIns = self.m_curIns
	if not tIns then
		tIns = WorldCraftShopImpl.s_mgrIns
		self.m_curIns = tIns
	end
	return tIns
end

function WorldCraftShopImpl:gridAtIndex(tabView, idx)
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

function WorldCraftShopImpl:getCellClass()
    return WorldCraftShopImpl.s_cellClass or WorldCraftShopCell
end

function WorldCraftShopImpl:updateNode()
    RacingExchangeStoreNode.updateNode(self)
    if self.m_parentView then
        self.m_parentView:setSpecialInfo()
    end
    local _ = self.m_parentIns and self.m_parentIns:trySetIconAndNum()
end


return WorldCraftShopNode