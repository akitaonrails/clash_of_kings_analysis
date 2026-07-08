local LuaGoldExchangeMoreListView = class("LuaGoldExchangeMoreListView",
    function()
        return PopupBaseView:create()
    end
)
LuaGoldExchangeMoreListView.__index = LuaGoldExchangeMoreListView
local LibaoGroupShowView = Drequire("game.LiBao.LibaoGroupShowView")

local itemCellSize = CCSize(520, 80)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")

local MoreListHandler = {}

local function parse_show_type( show_type,itemData )
    if not table.isNilOrEmpty( itemData ) and not string.isNilOrEmpty( itemData.diamondPay ) and itemData.diamondPay == '1' then
        return 'diamon_type'
    end

    return show_type
end

function LuaGoldExchangeMoreListView:create(itemData, isSmallType)
    local tFunc = MoreListHandler[parse_show_type(itemData.show_type,itemData)]
    local viewClass = tFunc and tFunc(itemData) or LuaGoldExchangeMoreListView
	local view = viewClass.new()
	if view:initView(itemData, isSmallType) == false then
		return nil
	end
    LiBaoController.getInstance():markViewNeedDel(view)
  	return view
end

function LuaGoldExchangeMoreListView:initView(itemData, isSmallType)
	if self:init(true, 0) == false then
		print("LuaGoldExchangeMoreListView init error")
    	return false	
	end
    if not isSmallType then
        isSmallType = false
    end

    local size =    self:getContentSize()
    local payNode =  Drequire("game.LiBao.BullionPayment.BullionPaymentTitle"):create(self,ccp(0,size.height- 66))
    

    self.isSmallType = isSmallType
	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_GoldExchangeMoreListView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("LuaGoldExchangeMoreListView loadccb error")
		return false
	end
	local realSize = getWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)
    
      self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_pNodePrice ,hideNodeName = "m_pNodePrice",parent = self})

  	local scale
  	self.nodeScale = 1
  	local offset = 0
  	local viewSize = nodeccb:getContentSize()
  	if self.m_bIsPad then
  		nodeccb:setScale(2)
  		self.nodeScale = 2
  	end

  	self.ccbNode = nodeccb
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	self:registerTouchFuncs()

  	self.m_data = itemData
  	self:initViewData()

  	local btnSize = self.m_costBtn:getContentSize()
  	local btnLight = ButtonLightEffect:call("create", btnSize, cc.c3b(255, 255, 255))
  	self.m_costBtn:addChild(btnLight)
  	btnLight:setPosition(cc.p(btnSize.width*0.5, btnSize.height*0.5))
	CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_STOP_SCROLL)
    return true
end

function LuaGoldExchangeMoreListView:onEnter()
	--self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    if self.m_entryId then
        unscheduleLuaScriptFunc(self.m_entryId)
        self.m_entryId = nil
    end
    self.m_entryId = scheduleLuaScriptFunc(self, self.update)
    registerScriptObserver(self, self.initViewData, GOLDEXCHANGE_SHOW_REFRESH)
end

function LuaGoldExchangeMoreListView:onExit()
	--self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    unscheduleLuaScriptFunc(self.m_entryId)
    self.m_entryId = nil
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_REFRESH)
end

function LuaGoldExchangeMoreListView:onTouchBegan(x, y)
	self.touchType = 0
	if not touchInside(self.m_buildBG, x, y) then
		self.touchType = 1
	end

	return true
end
function LuaGoldExchangeMoreListView:onTouchMoved(x, y)

end

function LuaGoldExchangeMoreListView:onTouchEnded(x, y)
	if self.touchType == 1 and not touchInside(self.m_buildBG, x, y) then
        LiBaoController.getInstance():unmarkViewNeedDel(self)
		CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_SCROLL)
		PopupViewController:call("removePopupView", self)
	end
end

function LuaGoldExchangeMoreListView:update(dt)
end

function LuaGoldExchangeMoreListView:onClickCostBtn()
    local needRemoveMarkView = LiBaoController.getInstance():getIsNeedRemoveMarkView()
    if needRemoveMarkView then 
        LiBaoController.getInstance():doRemoveViewNeedDel()
        LiBaoController.getInstance():setIsNeedRemoveMarkView(false)
    else
        PopupViewController:call("removePopupView", self)
    end
    local touchPos = 3
    if self.isSmallType then
        touchPos = 4
    end
    LiBaoController.getInstance():callPayment(self.m_data.id, touchPos)
end

--itemCell
local itemCell = class("itemCell", function()
    return CCTableViewCell:new()
end)
function itemCell:create(param)
    self:refresh(param)
    return self
end

function itemCell:refresh(param)
    if self.cell then
        self.cell:removeFromParent()
        self.cell = nil
    end
    self.itemData = param.itemData
    if self.itemData.type == 10 then
        local cell = LibaoGroupShowView.new({
            itemData = self.itemData,
            -- cellWidth = 580,
            cellHeight = itemCellSize.height,
            showType = 1,
        })
        self:addChild(cell)
        self.cell = cell
        cell:setPositionX(itemCellSize.width*0.5)
        cell:setPositionY(5)
    else
        -- package.loaded["game.LiBao.LuaGoldExchangeCommonCell"] = nil
        local cell = Drequire("game.LiBao.LuaGoldExchangeCommonCell").new(param)
        self:addChild(cell)
        self.cell = cell
        cell:setPositionX((itemCellSize.width - cell:getContentSize().width)*0.5)
        self.cell:refresh(param)
    end
end

function itemCell.getCellSize(itemData)
    if itemData.type == 10 then
        return cc.size(itemCellSize.width, LibaoGroupShowView.getCellHeight(itemData, itemCellSize.height)+10)
    else
        return itemCellSize
    end
end


function LuaGoldExchangeMoreListView:initViewData()
    self.m_getLabel:setString(_lang_1("115073",""))

    local itemData = self.m_data

    -- 礼包价格
    local oldprice = LuaController:call("getDollarString", itemData.oldprice, "")
    local newprice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    self.m_oldPriceLabel:setString(oldprice)
    self.m_newPriceLabel:setString(newprice)
    
    self.m_goldNumText:setString(itemData.gold_doller)

    if self.payButton then 
        local  bullionPrice = math.ceil(tonumber( itemData.dollar or 0))
        self.payButton:setString(bullionPrice)
    end 
    
    self.m_soleOutSpr:setVisible(false)
    if itemData.bought then
        self.m_soleOutSpr:setVisible(true)
        self.m_costBtn:setEnabled(false)
    end

    if itemData.only_once == "1" then
        self.m_descLabel:setString(getLang("101237"))
    end

    local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
    local open_gaiban = ModifyLibaoMgrInst:isOpen()
    self.m_oriSpr:setVisible(not open_gaiban)
    self.m_descLabel:setVisible(not open_gaiban)
    
    self.m_newSpr1:setVisible(open_gaiban)
    self.m_newSpr2:setVisible(open_gaiban)


    self.m_titleLabel:setString(getLang(itemData.name))

    local listViewSize = self.m_infoList:getContentSize()
    local groupBtnHeight = 80
    if itemData.options then
        -- 存在组合礼包
        if not self.groupBaseNode then
            local baseNode = cc.Node:create()
            self.groupBaseNode = baseNode
            self.m_infoList:addChild(baseNode)
            baseNode:setPosition(cc.p(listViewSize.width*0.5, listViewSize.height - groupBtnHeight*0.5-5))
            -- 更多组合按钮
            local groupMoreBtn = LibaoGroupShowView.createGetMoreGroupBtn(0)
            baseNode:addChild(groupMoreBtn)
            groupMoreBtn:setEnabled(true)
            groupMoreBtn:addHandleOfControlEvent(function(eventName,sender)
                self:onTouchGroupMoreBtn()
            end, CCControlEventTouchUpInside)
            CCCommonUtilsForLua:call("setButtonTitle", groupMoreBtn, getLang("9450001"))
        else
            self.groupBaseNode:setVisible(true)
        end
        -- groupHeight = groupBtnHeight
        listViewSize = cc.size(listViewSize.width, listViewSize.height - groupBtnHeight)
    else
        if self.groupBaseNode then
            self.groupBaseNode:setVisible(false)
        end
    end

    self.itemTblList = LibaoCommonFunc.getGoldItemList(itemData, true)
    dump(self.itemTblList, "self.itemTblList is: ~~")
    if not self.m_tableViewList then
        local function createFunc(index)
            dump("LuaGoldExchangeAdView createFunc index "..index)
            local item = itemCell.new()
            return item:create({
                viewSize = listViewSize, 
                itemData = self.itemTblList[index+1],
                showType = 1,
                index = index
            })
        end

        local function refreshFunc(cell, index)
            dump("LuaGoldExchangeAdView refreshFunc index "..index)
            cell:refresh({
                itemData = self.itemTblList[index+1],
                showType = 1,
                index = index
                })
        end

        local function cellSizeFunc(view, index)
            return itemCell.getCellSize(self.itemTblList[index+1])
        end

        local function _numFunc()
            return #self.itemTblList
        end

        self.m_tableViewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellTouchedEvent = cellTouchedEvent,
            cellSize    = itemCellSize,
            numFunc     = _numFunc,
            cellSizeFunc = cellSizeFunc,
        })

        self.m_infoList:addChild(self.m_tableViewList)
        self.listViewSize = listViewSize
    else
        self.m_tableViewList:setViewSize(listViewSize)
        self.m_tableViewList:reloadData()
    end
end

function LuaGoldExchangeMoreListView:onTouchGroupMoreBtn()
    dump("LibaoCommonView:onTouchGroupMoreBtn() ")
    local path = "game.LiBao.LibaoGroupMoreListView"
    package.loaded[path] = nil
    local groupMoreView = require(path):create(self.m_data)
    PopupViewController:addPopupView(groupMoreView)
end

MoreListHandler[ '204' ] = function ( itemData )
    if require("game.LiBao.MonthCard.MonthCardController").getInstance():isReturnPerOpen() then
        return Drequire("game.LiBao.LibaoMoreInfo.QijiShiInfo")
    end
end

MoreListHandler[ 'diamon_type' ] = function ( itemData )
    return Drequire("game.LiBao.LibaoMoreInfo.DiamondLibaoInfo")
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return LuaGoldExchangeMoreListView



