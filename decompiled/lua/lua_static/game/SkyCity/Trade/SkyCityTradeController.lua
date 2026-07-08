

local SkyCityTradeController = class("SkyCityTradeController")
SkyCityTradeControllerIns =  SkyCityTradeControllerIns or nil

local TradeSearchPlayerCmd = class("TradeSearchPlayerCmd",LuaCommandBase)
function TradeSearchPlayerCmd:create(name,serverId,callBack)	
	local ret = TradeSearchPlayerCmd.new()
	ret:initWithName("world.search.user.transaction")
	ret:putParam("name", CCString:create(name))
    ret:putParam("serverId", CCInteger:create(serverId))
	ret.callBack = callBack
	return ret
end

function TradeSearchPlayerCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
        CCSafeNotificationCenter:postNotification("MsgTradeSearchPlayerCmd",params)
        return tbl
    end
    if self.callBack then
       self.callBack(tbl)
    end
    CCSafeNotificationCenter:postNotification("MsgTradeSearchPlayerCmd", params)
    return true
end


local TradeMailGiftSendCmd = class("TradeMailGiftSendCmd",LuaCommandBase)
function TradeMailGiftSendCmd:create(params)	
	local ret = TradeMailGiftSendCmd.new()
	ret:initWithName("mail.gift.send")
	ret:putParam("transactionUid", CCString:create(params.transactionUid))
    ret:putParam("transactionServer", CCInteger:create(tonumber(params.transactionServer)))
    ret:putParam("contents", CCString:create(params.contents))
    ret:putParam("consum_item", CCString:create(params.consumeItem))
    ret:putParam("transactionGift", CCString:create(params.transactionGift))
    ret:putParam("transactionType", CCInteger:create(tonumber(params.transactionType)))
    ret:putParam("gift_item", CCString:create(""))
	return ret
end

function TradeMailGiftSendCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)	
	if type(tbl) == "boolean" then
       return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgTradeMailGiftSendCmd", params)
    CCCommonUtilsForLua:call("flyHint","","",getLang("110235"))
    return true
end

-- 交易类型
SkyCityTradeController.TransactionType = {
    DECORATION              = "0", -- 装饰品
}
-- 物品类型
SkyCityTradeController.SCTradeItemType = {
    None				    = 0, 
	Good				    = 1, -- 装饰箱
    Ornament			    = 2, -- 装饰品
}
function SkyCityTradeController.getInstance()
	if  SkyCityTradeControllerIns == nil then
        SkyCityTradeControllerIns = SkyCityTradeController.new()
	end
	return SkyCityTradeControllerIns
end

function SkyCityTradeController:openTradeView()
    local view = Drequire("game.SkyCity.Trade.SkyCityTradeView"):create()
    PopupViewController:addPopupInView(view)
end

function SkyCityTradeController:reqSearchPlayer(name,serverId,callBack)
    local reqCmd = TradeSearchPlayerCmd:create(name,serverId,callBack)
    reqCmd:send()
end

function SkyCityTradeController:reqMailGiftSend(params)
    local reqCmd = TradeMailGiftSendCmd:create(params)
    reqCmd:send()
end

-- 获取可交易的ids
function SkyCityTradeController:getTransactionCfg()
    if table.isNilOrEmpty(self.m_transactionCfg) then
        self.m_transactionCfg = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('transaction')
        for _,v in pairs(xmlData) do
            if not self.m_transactionCfg[v.transaction_type] then 
                self.m_transactionCfg[v.transaction_type] = {}
            end
            self.m_transactionCfg[v.transaction_type][v.stuff_id] = v
        end
    end
    return self.m_transactionCfg
end

function SkyCityTradeController:getSCTransactionCfg()
    self:getTransactionCfg()
    local tcDatas = self.m_transactionCfg[SkyCityTradeController.TransactionType.DECORATION] or {}
    return tcDatas
end

return SkyCityTradeController