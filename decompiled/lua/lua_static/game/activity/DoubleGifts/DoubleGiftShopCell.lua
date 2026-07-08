-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:29
local DoubleGiftShopCell = class("DoubleGiftShopCell", cc.TableViewCell)

function DoubleGiftShopCell:ctor()
end
   

function DoubleGiftShopCell:create()
    local view = DoubleGiftShopCell.new()
    Drequire("game.activity.DoubleGifts.DoubleGiftShopCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function DoubleGiftShopCell:onEnter()

end

function DoubleGiftShopCell:onExit()
  
end

function DoubleGiftShopCell:initView()
	self.m_oriPosX = -150
    return true
end

function DoubleGiftShopCell:refreshCell( info,idx )
    local itemData = info
    self.itemData = itemData
    self.m_idx = idx
    if tonumber(itemData.id) > 0 then
        local tmp = string.gsub(itemData.product_id, "gold_", "")
        local sprid = tonumber(tmp) or 1
        if sprid > 5 then
            sprid = 5
        end

        if tmp == "8" and itemData.dollar == "0.99" then
        	sprid = 1
        end

        local sprite = CCLoadSprite:call("createSprite", "Icon_Gold_0"..sprid.."_gold_new.png")
        self.ui.m_iconNode:addChild(sprite)
        local dollar = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self:setGoldNum(dollar)
        self.ui.m_goldNum:setString(CC_CMDITOA(tonumber(itemData.gold_doller)))
        local leftCount = DataController.DoubleGiftMgrInst:getLeftDoubleGiftsCount(itemData.product_id)
        local isEnable = leftCount ~= 0
        self.ui.m_buyBtn:setEnabled(isEnable)
        self.ui.m_desText:setString(getLang("9461106",leftCount))
    else
    end
end

function DoubleGiftShopCell:setGoldNum( gold_str )
	local offx = self.m_offx
	if not offx then
		offx = {50,45,40,35,30,20,15,10,0}
		self.m_offx = offx
	end

	local px = offx[string.len(gold_str)] or 0
	self.ui.m_dollerNum:setString(gold_str)
	self.ui.m_goldNode:setPositionX(self.m_oriPosX + px)
end

function DoubleGiftShopCell:postHighMsg(  )
    local viewIns = self.itemData.parentIns
    if viewIns then
        viewIns:highLight(self.m_idx + 1)
    end
end

function DoubleGiftShopCell:onClickBuyBtn(pSender, event)
	-- local goldExchangeItem = LiBaoController.getInstance():makeExchangeItem(self.itemData)
	-- PayController:call("getInstance"):call("callPayment", goldExchangeItem)
    self:postHighMsg()
    LiBaoController.getInstance():callPayment(self.itemData.id, 1)
end

function DoubleGiftShopCell:setHighLight( isHigh )
    self.ui.m_highLight:setVisible(not not isHigh)
end

function DoubleGiftShopCell:onControlButton2(pSender, event)
    self:postHighMsg()
end


return DoubleGiftShopCell