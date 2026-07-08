
local superClass = require("game.LiBao.LuaGoldExchangeMoreListView")
local QijiShiInfo = class("QijiShiInfo",superClass)
-- QijiShiInfo.__index = QijiShiInfo
local LibaoGroupShowView = Drequire("game.LiBao.LibaoGroupShowView")

local itemCellSize = CCSize(520, 80)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")

local LiBaoDesc = class("LiBaoDesc",cc.Node)

function LiBaoDesc:ctor()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""

    ccbiURL = "ccbi/QijishiLibaoInfo.ccbi"
    local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
    if ccbNode == nil then
        dump("QijishiLibaoInfo loadccb error")
        return false
    end

    self:addChild(ccbNode)
end

function LiBaoDesc:setData( itemStoneData , itemTblList, data )
    self.m_data = data
    self.m_qijishi_node:setVisible(false)
    local isShowStoneAdd = nil
    if itemStoneData and itemTblList then
        local showIds = string.split(itemStoneData.returnExchangeIds,";")
        local isCanShow = table.find(showIds, function ( cur )
            return cur == self.m_data.id
        end)
        if isCanShow then
            local mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
            local infoList = mgrIns:getSpecialMonthCardInfo()
            -- dump(infoList.data[1].monthData, "QijiShiInfo:initViewData-------")
            if infoList and infoList.data and infoList.data[1] then 
                self.m_qijishi_node:setVisible(true)
                local hadActivate = itemStoneData.isBoughtMirStoneVIP == 1

                CCCommonUtilsForLua:call("setSpriteGray", self.spr_qijishi, not hadActivate)
                self.m_isActivity:setString(hadActivate and getLang("350436") or getLang("350435"))
                self.m_isActivity:setColor(hadActivate and cc.c3b(89, 225, 66) or cc.c3b(147, 147, 147))

                if hadActivate then
                    local leftTime
                    if infoList.data[1].monthData.mCount and infoList.data[1].monthData.mTimes then
                        leftTime = tonumber(infoList.data[1].monthData.mCount) - tonumber(infoList.data[1].monthData.mTimes)
                    end

                    local dateLabel = IFHyperlinkText:call("create","<s 18><c ECDCAAFF>" .. getLang("9000062", "<s 18><c 59E142FF>" .. leftTime .. "<s 18><c ECDCAAFF>"),self.m_lastDays:getContentSize(), true, false)
                    dateLabel:setAnchorPoint(cc.p(0, 0))
                    self.m_lastDays:removeAllChildren()
                    self.m_lastDays:addChild(dateLabel)
                end

                local stoneData = table.find(itemTblList, function ( cur )
                    if cur.itemId == itemStoneData.itemId then
                        return cur
                    end
                end)
                -- dump(stoneData,"table.find itemTblList")
                if stoneData then
                    -- self.m_ExtraNum:setString(tostring(math.ceil(stoneData.num*itemStoneData.returnPer/10000.0)))
                    isShowStoneAdd = true
                end

                local textArr = {
                    table.concat({"<s 18><c 4D2500FF>" , getLang("350386",""),"<s 18><c 59E142FF>" , itemStoneData.stoneSumNum}),
                    table.concat({"<s 18><c 4D2500FF>" , getLang("350387",""),"<s 18><c 59E142FF>" ,'\n', string.format("%.3f",itemStoneData.returnPer * 100) ,"%"}),
                    table.concat({"<s 18><c 4D2500FF>" , getLang("350388",""),"<s 18><c 59E142FF>" , tostring(math.ceil(stoneData.num*itemStoneData.returnPer))}),
                }
                local ts = self.m_txtNode:getContentSize()
                local tDescLabel = IFHyperlinkText:call("create",table.concat(textArr,'\n'),ts, true, false)
                self.m_txtNode:addChild(tDescLabel)
                tDescLabel:setPosition(cc.p(ts.width/2,ts.height/2))
            end  
        end
    end
    return isShowStoneAdd
end

function QijiShiInfo:initView(itemData, isSmallType)
    self.m_mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
	if self:init(true, 0) == false then
		print("QijiShiInfo init error")
    	return false	
	end
    if not isSmallType then
        isSmallType = false
    end
    self.isSmallType = isSmallType
	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_GoldExchangeMoreListView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("QijiShiInfo loadccb error")
		return false
	end
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)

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
    self.itemStoneData = self.m_mgrIns:getReturnPerStoneData()

    local pa = self.m_titleLabel:getParent()
    local tn = LiBaoDesc.new()
    pa:addChild(tn)
    self.m_infoDesc = tn

  	self:initViewData()

  	local btnSize = self.m_costBtn:getContentSize()
  	local btnLight = ButtonLightEffect:call("create", btnSize, cc.c3b(255, 255, 255))
  	self.m_costBtn:addChild(btnLight)
  	btnLight:setPosition(cc.p(btnSize.width*0.5, btnSize.height*0.5))
	CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_ADVERTISING_STOP_SCROLL)

    return true
end

local CellImplSuper = require("game.LiBao.LuaGoldExchangeCommonCell")
local CellImpl = class("cellImpl",CellImplSuper)

function CellImpl:refresh(params)
    CellImplSuper.refresh(self,params)
    self.isShowStoneAdd = params.isShowStoneAdd
    self.itemStoneData = params.itemStoneData

    if self.isShowStoneAdd then
        self.m_spritePriceBg:setVisible(false)
        self.m_numLabel:setVisible(false)
        local addStoneNum = math.ceil(self.itemData.num*self.itemStoneData.returnPer)

        local dateLabel = IFHyperlinkText:call("create","<s 20><c FEFDCBFF>X"..(self.itemData.num + (addStoneNum or 0)).."("..self.itemData.num.."+<s 20><c FF0000FF>" .. addStoneNum .. "<c FEFDCBFF>)",self.m_extraTxt:getContentSize(), true, false)
        dateLabel:setAnchorPoint(cc.p(0, 0))
        self.m_extraTxt:removeAllChildren()
        self.m_extraTxt:addChild(dateLabel)
    end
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
        local cell = CellImpl.new(param)
        self:addChild(cell)
        self.cell = cell
        cell:setPositionX((itemCellSize.width - cell:getContentSize().width)*0.5)
        self.cell:refresh(param)
    end
end

function itemCell.getCellSize(itemData)
    if itemData and itemData.type == 10 then
        return cc.size(itemCellSize.width, LibaoGroupShowView.getCellHeight(itemData, itemCellSize.height)+10)
    else
        return itemCellSize
    end
end


function QijiShiInfo:initViewData()
    self.m_getLabel:setString(_lang_1("115073",""))

    local itemData = self.m_data
    self.itemTblList = LibaoCommonFunc.getGoldItemList(itemData, true)


    -- 礼包价格
    local oldprice = LuaController:call("getDollarString", itemData.oldprice, "")
    local newprice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
    self.m_oldPriceLabel:setString(oldprice)
    self.m_newPriceLabel:setString(newprice)

    self.m_goldNumText:setString(itemData.gold_doller)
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

    local dataLen = #self.itemTblList
    local trimI = math.numInRange(dataLen - 2,0,1)
    self:setInfoListHeight(200 + trimI * itemCell.getCellSize().height )
    self.m_infoDesc:setPositionY(- trimI * itemCell.getCellSize().height )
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

    
    dump(self.itemTblList, "self.itemTblList is: ~~")

    --奇迹石月卡
    local isShowStoneAdd = self.m_infoDesc:setData(self.itemStoneData , self.itemTblList, self.m_data)
    local mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
    local ever_buy_vip = mgrIns:hasEverBuyVip()
    cclog("self.itemTblList length is %s",#self.itemTblList)
    if not self.m_tableViewList then
        local function createFunc(index)
            dump("LuaGoldExchangeAdView createFunc index "..index)
            local item = itemCell.new()
            return item:create({
                viewSize = listViewSize, 
                itemData = self.itemTblList[index+1],
                showType = 1,
                index = index,
                isShowStoneAdd = ever_buy_vip and isShowStoneAdd and self.itemStoneData and self.itemTblList[index+1].itemId == self.itemStoneData.itemId,
                itemStoneData = self.itemStoneData,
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

function QijiShiInfo:setInfoListHeight( height )
    local topEdge = self.m_topEdge
    local ts = self.m_infoList:getContentSize()
    if not topEdge then
        topEdge = self.m_infoList:getPositionY() + ts.height
        self.m_topEdge = topEdge
    end

    self.m_infoList:setContentSize(cc.size(ts.width,height))
    self.m_infoList:setPositionY(topEdge - height)
end

function QijiShiInfo:onClickCostBtn()
    local tFunc = function (  )
        superClass.onClickCostBtn(self)    
    end

    local mgrIns = require("game.LiBao.MonthCard.MonthCardController").getInstance()
    if mgrIns.libaoBuySecondNotice and mgrIns:libaoBuySecondNotice(self.m_data.id,tFunc) then
        return
    end

    superClass.onClickCostBtn(self)
end

return QijiShiInfo



