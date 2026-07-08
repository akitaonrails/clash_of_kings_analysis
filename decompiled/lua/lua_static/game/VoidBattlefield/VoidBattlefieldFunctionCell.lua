local VoidBattlefieldFunctionCell = class("VoidBattlefieldFunctionCell", function()
    return cc.Layer:create()
end)

local cellInfo = {{title=getLang("4514002"),bg="vacant_door_cell_bg_1.png",icon="vacant_door_cell_icon_1.png"},
                    {title=getLang("4514043"),bg="vacant_door_cell_bg_2.png",icon="vacant_door_cell_icon_2.png"},
                    {title=getLang("4514063"),bg="vacant_door_cell_bg_3.png",icon="vacant_door_cell_icon_3.png"},
                    {title=getLang("108100"),bg="vacant_door_cell_bg_4.png",icon="vacant_door_cell_icon_4.png"},
                    {title=getLang("4514064"),bg="vacant_door_cell_bg_5.png",icon="vacant_door_cell_icon_5.png"},
                    {title=getLang("4514065"),bg="vacant_door_cell_bg_6.png",icon="vacant_door_cell_icon_6.png"},
                    {title=getLang("140345"),bg="vacant_door_cell_bg_1.png",icon="vacant_door_cell_icon_1.png"},
                    {title=getLang("140345"),bg="vacant_door_cell_bg_1.png",icon="vacant_door_cell_icon_1.png"}}

VoidBattlefieldFunctionCell.__index = VoidBattlefieldFunctionCell
function VoidBattlefieldFunctionCell:create(idx)
    local ret = VoidBattlefieldFunctionCell.new()
    require("game.VoidBattlefield.VoidBattlefieldFunctionCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)
    return ret
end

function VoidBattlefieldFunctionCell:refreshCell(info , idx)
    local data = cellInfo[idx + 1]
    self.index = idx
    if data then 
        self.ui.m_title:setString(data.title)
        local frameCellBg = CCLoadSprite:call("loadResource", data.bg)
        local frameIconBg = CCLoadSprite:call("loadResource", "vacant_door_cell_icon_bg.png")
        local frameIcon = CCLoadSprite:call("loadResource", data.icon)
        self.ui.m_sprCellBg:setSpriteFrame(frameCellBg)
        self.ui.m_sprIconBg:setSpriteFrame(frameIconBg)
        self.ui.m_sprIcon:setSpriteFrame(frameIcon)
    end
end

function VoidBattlefieldFunctionCell:onEnterFrame()

end

function VoidBattlefieldFunctionCell:onEnter()
    
end

function VoidBattlefieldFunctionCell:onExit()
   
end

function VoidBattlefieldFunctionCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_spr9bg, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
    return false
end

function VoidBattlefieldFunctionCell:onTouchMoved(x, y)
end

function VoidBattlefieldFunctionCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_spr9bg, x, y) then
        if self.index == 0 then
            PopupViewController:call("removeAllPopupView")
            local view = Drequire("game.VoidBattlefield.VoidBattlefieldWorldMapView"):create(3)
            PopupViewController:call("addPopupInView", view)
        elseif self.index == 1 then
            local view = Drequire("game.VoidBattlefield.VoidBattlefieldShopView"):create()
            PopupViewController:call("addPopupInView", view)
        elseif self.index == 2 then
            local view = Drequire("game.VoidBattlefield.VoidBattlefieldTaskView"):create()
            PopupViewController:call("addPopupInView", view)
        elseif self.index == 3 then
            local view = Drequire("game.VoidBattlefield.VoidBattlefieldRankView"):create()
            PopupViewController:call("addPopupInView", view)
        elseif self.index == 4 then
            local view = Drequire("game.VoidBattlefield.VoidBattlefieldTombView"):create()
            PopupViewController:call("addPopupInView", view)
        elseif self.index == 5 then
            -- 灰度期间暂时屏蔽虚空权益
            LuaController:flyHint("", "", getLang("137782")) 
            -- local view = Drequire("game.VoidBattlefield.VoidBattlefieldProfitView"):create()
            -- PopupViewController:call("addPopupInView", view)
        else
            --功能尚未开放
            LuaController:flyHint("", "", getLang("137782")) 
        end
    end
end

return VoidBattlefieldFunctionCell