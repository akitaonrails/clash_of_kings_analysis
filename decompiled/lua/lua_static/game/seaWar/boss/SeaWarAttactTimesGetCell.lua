-- 新海域攻击次数获取cell
local SeaWarAttactTimesGetCell = class("SeaWarAttactTimesGetCell", function() 
    return cc.Layer:create() 
end)

function SeaWarAttactTimesGetCell:create()
    local view = SeaWarAttactTimesGetCell.new()
    Drequire("game.seaWar.boss.SeaWarAttactTimesGetCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarAttactTimesGetCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarAttactTimesGetCell:refreshCell( data, idx )
    self.data = data
    self.type = atoi(data.type)
    self.typeStr = data.typeStr
    self.saEcCount = atoi(data.saEcCount)
    self.saEcItem = atoi(data.saEcItem)
    
    -- self.ui.m_desLabel1:setString(getLang("140242", atoi(data.saEcMax)))
    self.ui.m_desLabel1:setString(getLang("80000051"))
    self.ui.m_nodeInfo:setVisible(true)
    self.ui.m_btnExchange:setVisible(self.type == 1)
    self.ui.m_btnBuy:setVisible(self.type == 2)
    local name = CCCommonUtilsForLua:call("getPropById", data.saEcItem, "name")
    local icon = CCCommonUtilsForLua:call("getPropById", data.saEcItem, "icon") .. ".png"
    if self.type == 1 then 
        self:setItemCount()
        self.ui.m_nameLabel:setString(getLang(name))
        self.ui.m_nameLabel:setPositionY(105)
    else
        local goldList = LiBaoController.getInstance():getGoldExchangeList()
        local itemData = goldList[self.data.exchange_id]
        if itemData then
            local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, newPrice)
        else
            self.ui.m_btnBuy:setVisible(false)
        end
        self.ui.m_numLabel:setString("x" .. data.exchange_num)
        self.ui.m_nameLabel:setString(getLang(data.exchange_des))
        self.ui.m_nameLabel:setPositionY(67)
        self.ui.m_desLabel1:setString("")
        self.ui.m_desLabel2:setString("")
    end

    local sf = CCLoadSprite:call("getSF",  icon) 
    self.ui.m_iconSprite:setSpriteFrame(sf)
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 85, true)
    self.notOp = data.notOp
end

function SeaWarAttactTimesGetCell:setItemCount()
    self.data.saEcCount = self.saEcCount
    self.ui.m_desLabel2:setString(getLang("180116", self.saEcCount))

    local tinfo = ToolController:call("getToolInfoForLua", self.saEcItem)
    if nil ~= tinfo then
        local num = tinfo:call("getCNT")
        self.ui.m_numLabel:setString("x" .. num)
        self.ui.m_btnExchange:setEnabled(num > 0 and self.saEcCount > 0)
    else
        self.ui.m_numLabel:setString("x0")
        self.ui.m_btnExchange:setEnabled(false)
    end
end

function SeaWarAttactTimesGetCell:onClickExchange(pSender, event)
    if self.notOp then
        LuaController:flyHint("", "", getLang("80000155"))
        return
    end
	local  requestParam = {
		{"type",CCString:create(self.typeStr)},
	}
    utils.requestServer("seeAreaWorld.sa_ec_opt",requestParam,nil,function ( tbl )
        -- dump(tbl, "seeAreaWorld.sa_ec_opt", 10)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
        self.saEcCount = self.saEcCount - 1
        if self.setItemCount then
            self:setItemCount()
        end
        postNotification("MsgSeaWarAttactTimesUpdate")
    end)
end

function SeaWarAttactTimesGetCell:onClickBuy(pSender, event)
	LiBaoController.getInstance():callPayment(self.data.exchange_id)
end

return SeaWarAttactTimesGetCell