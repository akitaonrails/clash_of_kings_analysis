-- 制作-数量选择
local AlchemyWorkShopMakeSelectNumView = class("AlchemyWorkShopMakeSelectNumView", function()
    return PopupBaseView:create()
end)
local AwsCtl = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()

function AlchemyWorkShopMakeSelectNumView:create(data, okCallBack)
    local view = AlchemyWorkShopMakeSelectNumView.new()
    Drequire("game.workShop.Alchemy2024.AlchemyWorkShopMakeSelectNumView_ui"):create(view, 0)
	if view:initView(data, okCallBack, cancleCallBack) == false then
		return nil
	end
  	return view
end

function AlchemyWorkShopMakeSelectNumView:initView(data, okCallBack)
    self.data = data
    self.okCallBack = okCallBack
    if not data then return false end
    self.curItemId = data.formulaId
    self.formulaConfig = AwsCtl.model:getFormulaConfigById(self.curItemId)
    if not self.formulaConfig then return false end

    self.curItemCount = 1
    local items,fullState,maxNum = AwsCtl:getAlchemyItems(self.formulaConfig.makeMaterials, 1, self.formulaConfig.max)
    self.limtNum = maxNum

    self:createSlider()
    self:updateItem(true)
    registerTouchHandler(self)
end

function AlchemyWorkShopMakeSelectNumView:updateItem(isInitState)
    local itemTag = 3001
    local itemNode = self.ui.m_itemNode:getChildByTag(itemTag)
    if not itemNode then
        itemNode = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell"):create() 
        local cSize = itemNode:getContentSize()
        itemNode:setPosition(cc.p(-cSize.width*0.5, -cSize.height*0.5))
        itemNode:setTag(itemTag)
        self.ui.m_itemNode:addChild(itemNode)
    end
    local info = string.split(self.formulaConfig.itemIds, ";")
    local itemId = info[1]
    local itemInfo = {
        itemId = itemId,
        itemType = 0,
        isSelected = false,
        num = tonumber(info[2]) * self.m_currNum,
    }
    itemNode:refreshCell(itemInfo, 0)
    
    if isInitState then
        local desc = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "description")
        AwsCtl:setLogDesc(self.ui.m_infoList, getLang(desc), 20, cc.c3b(184,172,132))
    end
    self:updAlchemyItemNode(self.ui.m_nodeNeed, self.formulaConfig.makeMaterials, 0, 0, self.m_currNum)
    self:updateTime()
end

function AlchemyWorkShopMakeSelectNumView:updAlchemyItemNode(node, configStr, showOwnNum, itemType, makeNum)
    local items = AwsCtl:getAlchemyItems(configStr, itemType)
    local width = #items * 110
    local scrollWidthMax = 500
    local scrollWidth = width>scrollWidthMax and scrollWidthMax or width
    local scrollHeight = 115

    for k, v in ipairs(items) do
        v.showOwnNum = atoi(showOwnNum)
        v.isSelected = false
        v.showDetail = true
        if atoi(makeNum) > 1 then
            v.num = v.num * atoi(makeNum)
        end
    end
    self.items = items

    local off = nil
    local tableView = node:getChildByTag(666)
    if not tableView then
        local viewSize = cc.size(scrollWidth, scrollHeight)    
        tableView = cc.TableView:create(viewSize)
        tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        tableView:setDelegate()
        tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        tableView:setPosition(CCPoint(-scrollWidth/2, -scrollHeight/2))
        node:addChild(tableView)
        tableView:setTag(666)
    else
        off = tableView:getContentOffset()
    end
    
    tableView:reloadData()
    if off ~= nil then
        tableView:setContentOffset(off)
    end
    tableView:setTouchEnabled(scrollWidth >= scrollWidthMax)
end

function AlchemyWorkShopMakeSelectNumView:cellSizeForTable(tab, idx)
    return 110, 110
end

function AlchemyWorkShopMakeSelectNumView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell'):create()
    end
    cell:setScale(0.8)
    cell:refreshCell(self.items[idx+1], idx)
    return cell
end

function AlchemyWorkShopMakeSelectNumView:numberOfCellsInTableView(tab)
    return #self.items
end

function AlchemyWorkShopMakeSelectNumView:updateTime()
    local _time = self.formulaConfig.time * self.m_currNum
    self.ui.m_lblTime:setString(format_time(_time)) 
end

function AlchemyWorkShopMakeSelectNumView:createSlider()
    local maxNum = self.limtNum
    --最大数量、当前数量
    self.m_maxNum = maxNum
    local preShowNumCount = 1 
    self.m_currNum = math.min(preShowNumCount, maxNum) 
    local progressWidth = self.ui.m_progressBg:getContentSize().width
    self.ui.m_numMaxText:setString("/"..tostring(self.m_maxNum))
    --滑动条、输入框
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
    
    local proSp = CCLoadSprite:call("createSprite", "Common666_1tili.png")
    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    local a = proSp:getContentSize()
    self.m_slider = CCSliderBar:call("createSlider", m_sliderBg, proSp, thuSp)
    self.m_slider:setProperty("isPrecies", true)
    self.m_slider:setMinimumValue( self.m_currNum )
    self.m_slider:setMaximumValue( self.m_maxNum )
    self.m_slider:call("setProgressScaleX", progressWidth/proSp:getContentSize().width)
    self.m_slider:setTag(1)
    self.m_slider:call("setLimitMoveValueEx", 25)
    self.m_slider:addHandleOfControlEvent(function(pSender) self:valueChange(pSender) end, CCControlEventValueChanged)
    self.ui.m_sliderNode:addChild(self.m_slider)

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText(tostring(self.m_currNum))
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(self.m_editBox)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
        elseif tostring(pSender) == "ended" then

        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)

    self.ui.m_subBtn:setSwallowsTouches(false)
    self.ui.m_addBtn:setSwallowsTouches(false)
end

function AlchemyWorkShopMakeSelectNumView:valueChange(pSender)
    local value = self.m_slider:getValue()
    value = math.round(value)

    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self:updateItem()
end

function AlchemyWorkShopMakeSelectNumView:editBoxReturn()
    local value = self.m_editBox:getText()
    value = tonumber(value)
    self:checkValue(value)
end

function AlchemyWorkShopMakeSelectNumView:checkValue(value)
    value = math.max(0, math.min(value, self.m_maxNum))
    if value <=0 then value = 1 end
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self.m_slider:setValue(self.m_currNum)
    self:updateItem()
end

function AlchemyWorkShopMakeSelectNumView:onAddClick()
    self:checkValue(self.m_currNum+1)
end

function AlchemyWorkShopMakeSelectNumView:onSubClick()
    self:checkValue(self.m_currNum-1)
end

function AlchemyWorkShopMakeSelectNumView:onOkBtnClick()
    local param = self.data
    param.num = self.m_currNum
    self:call("closeSelf")
    if self.okCallBack then 
        self.okCallBack(param)
    end
end

function AlchemyWorkShopMakeSelectNumView:onCloseButtonClick()
    self:call("closeSelf")
end

function AlchemyWorkShopMakeSelectNumView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function AlchemyWorkShopMakeSelectNumView:onTouchEnded(x, y)
    if tonumber(x) == nil then 
        return 
    end

	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:call("closeSelf")
	end
end

return AlchemyWorkShopMakeSelectNumView