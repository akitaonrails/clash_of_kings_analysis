local RandomLibao = class("RandomLibao",
    function()
        return PopupBaseView:create()
    end
)
RandomLibao.__index = RandomLibao

local LOG_RANDOMLIBAO_ENTRANCE = "logRandomLibaoEntrance"
local LOG_RANDOMLIBAO_RANDOM = "logRandomLibaoRandom"
-- local LOG_RANDOMLIBAO_BUY = "logRandomLibaoBuy"

-------------------------------------------- RandomLibaoCell Start --------------------------------------------
local RandomLibaoCellSize = CCSize(560, 160)
local RandomLibaoCell = class("RandomLibaoCell", function()
    return CCTableViewCell:new()
end)

function RandomLibaoCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/GoldExchangeRandomCell.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		Dprint("ActivityBankView loadccb error")
		return false
	end
	local baseNode = self["m_node_1"]
	self.numLblX = baseNode:getChildByTag(7):getPositionX()
	self.numBgX = baseNode:getChildByTag(8):getPositionX()

	self:setContentSize(RandomLibaoCellSize)
	self:addChild(nodeccb)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setSwallowsTouches(false)

    self.descNode = param.descNode
	self:refresh(param)
    return self
end

function RandomLibaoCell:refresh(param)
	local data = param.itemData
	self.data = data

	for i = 1, 4 do
		local baseNode = self["m_node_"..i]
		if data[i] then
			local itemId = data[i][1]
			local num = tonumber(data[i][2])
			baseNode:setVisible(true)
			CCCommonUtilsForLua:createGoodsIcon(tonumber(itemId), baseNode:getChildByTag(5), CCSize(86, 86))
			-- baseNode:getChildByTag(5):getChildByTag(GOODS_BG_TAG):setVisible(false)
			baseNode:getChildByTag(8):setString(tostring(num))
			if num == 1 then
				baseNode:getChildByTag(2):setVisible(false)
				baseNode:getChildByTag(3):setVisible(false)

				baseNode:getChildByTag(7):setPositionX(self.numLblX - 10)
				baseNode:getChildByTag(8):setPositionX(self.numBgX - 10)
			elseif num == 2 then
				baseNode:getChildByTag(2):setVisible(false)
				baseNode:getChildByTag(3):setVisible(true)
				baseNode:getChildByTag(7):setPositionX(self.numLblX - 5)
				baseNode:getChildByTag(8):setPositionX(self.numBgX - 5)
			else
				baseNode:getChildByTag(2):setVisible(true)
				baseNode:getChildByTag(3):setVisible(true)
				baseNode:getChildByTag(7):setPositionX(self.numLblX)
				baseNode:getChildByTag(8):setPositionX(self.numBgX)
			end
			local name = CCCommonUtilsForLua:getPropById(itemId, "name")
			baseNode:getChildByTag(6):setString(getLang(name))
		else
			baseNode:setVisible(false)
		end
	end
end

function RandomLibaoCell:onTouchBegan(x, y)
	self.touchItem = false
	for i = 1, 4 do
		if self.data[i] then
			local itemId = self.data[i][1]
			if touchInside(self["m_node_"..i], x, y) then
				self.descNode:setVisible(true)
				local name = CCCommonUtilsForLua:getPropById(itemId, "name")
				local content = CCCommonUtilsForLua:getPropById(itemId, "description")
				self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
				self.touch_x = x
				self.touch_y = y
				self.touchItem = true
				return true
			end
		end
	end
end
function RandomLibaoCell:onTouchMoved(x, y)
	if self.touchItem then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.descNode:setVisible(false)
			self.touchItem = false
		end
	end
end
function RandomLibaoCell:onTouchEnded(x, y)
	if self.touchItem then
		self.descNode:setVisible(false)
		self.touchItem = false
	end
end


-------------------------------------------- RandomLibaoCell End --------------------------------------------

function RandomLibao:create(dict)
	local view = RandomLibao.new()
	if view:initView(dict) == false then
		return nil
	end
  	return view
end

function RandomLibao:initView(dict)
	if self:init(true, 0) == false then
		dump("RandomLibao init error")
    	return false	
	end

	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/GoldExchangeRandomView.ccbi"
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		dump("RandomLibao loadccb error")
		return false
	end
		dump("RandomLibao init ing ~~~~~~~~~~")
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(nodeccb)
  	if self.m_bIsPad then
  		nodeccb:setScale(2.4)
  		addWrapSprite(self.m_bgWrapNode, "activity1_wall.png", self.m_downBgNode:getPositionY())
  	else
  		-- nodeccb:setPosition(cc.p((realSize.width-640)*0.5, (realSize.height-852)*0.5))
  		local offset = realSize.height - 852
  		nodeccb:setPositionY(offset)
  		-- self.m_downBgNode:setPositionY(self.m_downBgNode:getPositionY()-offset)
  		local listNodeSize = self.m_listNode:getContentSize()
  		self.m_listNode:setContentSize(CCSize(listNodeSize.width, listNodeSize.height+offset))
  		self.m_listNode:setPositionY(self.m_listNode:getPositionY()-offset)
  		self.m_downNode:setPositionY(0)
  		addWrapSprite(self.m_bgWrapNode, "activity1_wall.png", self.m_downBgNode:getPositionY()+offset)
  		self.m_downNode:setPositionY(self.m_downNode:getPositionY()- offset)

  		self.m_nodeBuy:setPositionY(self.m_nodeBuy:getPositionY()-offset)

  		dump(self.m_btnGivePackage, "m_btnGivePackage is: ")
  	end
  	self.m_descLabel:setString(getLang("101237"))

    -- 弹出tips
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.m_descBaseNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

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

  	-- self:initSubscibeView()
    return true
end

function RandomLibao:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	self.exchangeList = LiBaoController.getInstance():getExchangeListByShowType("20")
	-- self.exchangeList = LiBaoController.getInstance():getExchangeListByShowType("")

	if table_is_empty(self.exchangeList) then
		dump(" no RandomLibao ~~~~~~~~~~")
		-- PopupViewController:comFunc("removeLastPopupView", 0)
		return
	else
		dump(self.exchangeList, "exchangeList is: ")
	end
	self.curItem = nil
	self:updateRandomLibao()
end

function RandomLibao:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function RandomLibao:update(dt)
	self:setLibaoLeftTime()
end

function RandomLibao:onTouchBegan(x, y)
	
end

function RandomLibao:onTouchMoved(x, y)

end

function RandomLibao:onTouchEnded(x, y)
	
end

function RandomLibao:onClickRefreshBtn()
	self:updateRandomLibao()
end
function RandomLibao:onClickCostBtn()
	if self.curItem and self.curItem.id then
		dump("callPayment itemId is: "..self.curItem.id)
		PopupViewController:comFunc("removeLastPopupView", 0)
        LiBaoController.getInstance():callPayment(self.curItem.id, 5)
	end
end

function RandomLibao:onClickCloseBtn()
    PopupViewController:comFunc("removeLastPopupView", 0)
end

function RandomLibao:updateRandomLibao()
	-- dump(self.exchangeList)
	if #self.exchangeList == 1 then
		self.curItem = self.exchangeList[1]
	else
		-- 必须每次不一致
		local num = math.random(#self.exchangeList)
		local item = self.exchangeList[num]
		if item == self.curItem 
			or item.item == ""
			then
			self:updateRandomLibao()
			return
		else
			self.curItem = item
		end
	end
	self:initLibaoData()
end

function RandomLibao:setLibaoLeftTime()
	-- body
	local curTime = getWorldTime()
	local lastTime = 0
	local m_dataItem = self.curItem
	if m_dataItem.time > 0 then
		local gapTime = m_dataItem["end"] - curTime
		local count = math.floor(gapTime/(m_dataItem.time*3600))
		lastTime = m_dataItem["end"] - (m_dataItem.time*3600)*count- curTime;
	else
		lastTime = m_dataItem["end"] - curTime
	end
	
	if lastTime <= 0 then
		self.m_costBtn:setEnabled(true);
        PopupViewController:call("removeAllPopupView")
	else
		self.m_timeLabel:setString(format_time(lastTime))
	end
end

function RandomLibao:initLibaoData()
	dump(self.curItem, "initLibaoData item is:")
	local m_dataItem = self.curItem

	self.m_titleLabel:setString(getLang(m_dataItem.name))
	self:setLibaoLeftTime()

	-- 消费价格
	local oldPrice = LuaController:call("getDollarString", m_dataItem.oldprice, "")
	self.m_oldPriceLabel:setString(oldPrice)
	local curPrice = LuaController:call("getDollarString", m_dataItem.dollar, m_dataItem.product_id)
    self.m_newPriceLabel:setString(curPrice)

    -- 刷新按钮
    CCCommonUtilsForLua:setButtonTitle(self.m_costBtn, getLang("104932"))
    
    -- 百分比
    self.m_percentLabel:setString(m_dataItem.percent.."%")
    -- self.m_percentLabel:setScale(1.2)

    dump(CC_CMDITOA(m_dataItem.gold_doller), " dollar is: ")
    self.m_getGoldNumText:setString(CC_CMDITOA(m_dataItem.gold_doller))

    if (m_dataItem.bought) then
        self.m_soleOutSpr:setVisible(true)
        self.m_costBtn:setEnabled(false)
    else
    	self.m_soleOutSpr:setVisible(false)
        self.m_costBtn:setEnabled(true)
    end

    if m_dataItem.m_slogan ~= "" then
    	self.m_upDesLabel:setString(getLang(m_dataItem.m_slogan))
    elseif self.curItem.item ~= "" then
    	local goldNum = tonumber(m_dataItem.gold_doller)
    	local itemTmpList = string.split(self.curItem.item, "|")
    	local goodsPrice = 0
    	for key, str in pairs(itemTmpList) do
    		local tbl = string.split(str, ";")
    		dump(tbl, "tbl is: ")
    		local itemId = tbl[1]
    		local num = tonumber(tbl[2])
    		local price = tonumber(CCCommonUtilsForLua:getPropById(itemId, "price")) or 0
    		goodsPrice = goodsPrice + price*num
    	end

    	if goldNum > 0 or goodsPrice > 0 then
    		self.m_upDesLabel:setString(getLang("9000032", goldNum, goodsPrice))
    	end
    end

    -- 设置图片
    -- cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
    if self.m_titleSpr then
    	local path = cc.FileUtils:getInstance():getWritablePath() .. "lua/resources/"..m_dataItem.popup_image..".plist"
    	cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
    	local picPath = m_dataItem.popup_image.."_view_v4.jpg"
		local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picPath)
		if not frame then
			frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(m_dataItem.popup_image.."_view_v4.png")
		end
		if not frame then
			frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
		end
		self.m_titleSpr:setSpriteFrame(frame)
    end

    if m_dataItem.only_once == "1" then
    	self.m_descLabel:setVisible(true)
    else
    	self.m_descLabel:setVisible(false)
    end
    self:initItemList()
end

function RandomLibao:initItemList()
	-- local m_dataItem = self.curItem
	local itemListStr = self.curItem.item .."|"..self.curItem.equipment
	local itemTmpList = string.split(itemListStr, "|")
	for key, str in pairs(itemTmpList) do
		if str == "" then
			itemTmpList[key] = nil
		else
			local tbl = string.split(str, ";")
			itemTmpList[key] = tbl
		end
	end

	local newTbl = {}
	local k = 1
	-- while itemTmpList[k*4 - 3] do
	-- 	newTbl[#newTbl+1] = {itemTmpList[k*4-3], itemTmpList[k*4-2], itemTmpList[k*4], itemTmpList[k*4]}
	-- 	k = k + 1
	-- end
	local index = #itemTmpList
	while itemTmpList[index] do
		newTbl[#newTbl+1] = {itemTmpList[index], itemTmpList[index-1], itemTmpList[index-2], itemTmpList[index-3]}
		index = index - 4;
	end

	self.itemList = newTbl

	if self._tableviewList then
		-- self._tableviewList:reloadData()
		self._tableviewList:resetListByNumChange(#self.itemList)
	else
		local listViewSize = self.m_listNode:getContentSize()

		local function createFunc(index)
	        local item = RandomLibaoCell.new()
	        return item:create({
	            viewSize = listViewSize, 
	            itemData = self.itemList[index+1],
	            descNode = self.descNode
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.itemList[index+1]
	        	})
	    end

		self._tableviewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        cellNum     = #self.itemList,
	        cellSize    = RandomLibaoCellSize,
	    })

	    self.m_listNode:addChild(self._tableviewList)
	    self.listViewSize = listViewSize
	end
end

return RandomLibao



