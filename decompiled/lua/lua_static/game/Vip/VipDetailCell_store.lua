local VipDetailCell_store = class("VipDetailCell_store",
	function()
        return cc.Layer:create() 
	end
)
VipDetailCell_store.__index = VipDetailCell_store

function VipDetailCell_store:ctor(params)
    local  proxy = cc.CCBProxy:create()
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 514, true)

    local  node  = CCBReaderLoad("Lua_VipDetailCell_storeCell", proxy, self)
    if(nil == node) then
        return
    end
    
    self:addChild(node)
    self.ccbNode = node
    self:setContentSize(node:getContentSize())

    registerNodeEventHandler(self)
    self.m_desText:setString(getLang("103091"))

    self:initData()
	return self
end

function VipDetailCell_store:initData()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.SVIPLevel = playerInfo:getProperty("SVIPLevel")
    self.svipShop_level = playerInfo:getProperty("svipShop_level")
    local SVIPPoint = playerInfo:getProperty("SVIPPoint")
    local maxSPoint = VipUtil:call("getMaxSpoint")
    self.SVIPPoint = SVIPPoint - maxSPoint

    if self.SVIPLevel < 10 then
        CCCommonUtilsForLua:setButtonTitle(self.m_touchBtn, getLang("132146")) -- 132146=预览
        -- self.m_touchBtn:setEnabled(false)
    else
        -- 已激活
        if self.svipShop_level > 0 then
            CCCommonUtilsForLua:setButtonTitle(self.m_touchBtn, getLang("105850"))   -- 105850=进入
        else
            -- 未激活
            CCCommonUtilsForLua:setButtonTitle(self.m_touchBtn, getLang("190054"))
        end
    end
end

function VipDetailCell_store:onEnter()

end
function VipDetailCell_store:onExit()
    unregisterScriptObserver(self, RetGetSellItemMsg)
    GameController:call("getInstance"):call("removeWaitInterface")
end

function VipDetailCell_store:onTouchBegan(x, y)
    return false
end

function VipDetailCell_store:onTouchMoved(x, y)
end

function VipDetailCell_store:onTouchEnded(x, y)
end


function VipDetailCell_store:onClickTouchBtn()
    if self.svipShop_level > 0 then
        local view = Drequire("game.Vip.VipStoreView"):create()
        PopupViewController:addPopupInView(view)
    else
        local needPoint = tonumber(CCCommonUtilsForLua:getPropById("99033", "k1")) or 10000
        if self.SVIPLevel >= 10 then
            -- 弹出激活按钮
            local function confirmFunc()
                if self.SVIPPoint >= needPoint then
                    local VipStoreController = require("game.Vip.VipStoreController")
                    VipStoreController.activeSvipShip()
                    -- 增加监听，待收到数据更新后，重新获取界面
                    registerScriptObserver(self, self.onReceiveInfo, RetGetSellItemMsg)
                    GameController:call("getInstance"):call("showWaitInterface")
                else
                    LuaController:flyHint("", "", getLang("9400885"))
                end
            end
            local text = getLang("9400869", needPoint)
            local dialog = YesNoDialog:show(text, confirmFunc)
            dialog:call("showCancelButton")
        else
            local view = Drequire("game.Vip.VipStoreView"):create()
            PopupViewController:addPopupInView(view)
        end
    end
end

function VipDetailCell_store:onReceiveInfo(ref)
    unregisterScriptObserver(self, RetGetSellItemMsg)
    GameController:call("getInstance"):call("removeWaitInterface")
    local ret = ref:getValue()
    if not ret then
        return
    end
    local view = Drequire("game.Vip.VipStoreView"):create()
    PopupViewController:addPopupInView(view)
end

return VipDetailCell_store