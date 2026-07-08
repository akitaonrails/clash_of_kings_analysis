local iconWidth = 70
-------------------------------------------- RaceSettingIconCell Start --------------------------------------------
local RaceSettingIconCell = class("RaceSettingIconCell", function()
    return cc.Layer:create()
end)

function RaceSettingIconCell:create(id, name, desc, icon)
    local ret = RaceSettingIconCell.new()
    Drequire("game.civilization.raceSetting.RaceSettingIconCell_ui"):create(ret)
    if ret:initView(id, name, desc, icon) == false then
      return nil
    end
    return ret
end

function RaceSettingIconCell:initView( id, name, desc, icon)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    
    self.ui.node_desc:setVisible(false)
    self.ui.m_aniPicNode1_1:removeAllChildren()
    if id and name and desc and icon then
        -- local name = ""
        -- local name = CCCommonUtilsForLua:call("getPropById", id, "name")
        if name then
            self.ui.m_aniNameLabel1_1:setString(getLang(name))
            self.ui.m_desNameTxt:setString(getLang(name))
        end
        self.ui.m_desContentTxt:setString(getLang(desc))
        local spr = CCLoadSprite:call("createSprite", icon .. ".png")
        if spr then
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, iconWidth, true)
            self.ui.m_aniPicNode1_1:addChild(spr)
        end
    end

    return true
end
function RaceSettingIconCell:refreshCell(info , idx)
end

function RaceSettingIconCell:onEnter()
end

function RaceSettingIconCell:onExit()
end

function RaceSettingIconCell:onTouchBegan(x, y)
    if touchInside(self.ui.spr_bg , x , y) then
        self.ui.node_desc:setVisible(true)
        return true
    end
end
function RaceSettingIconCell:onTouchMoved(x, y)
    self.ui.node_desc:setVisible(false)
end
function RaceSettingIconCell:onTouchEnded(x, y)
    self.ui.node_desc:setVisible(false)
end

-------------------------------------------- RaceSettingIconCell End --------------------------------------------

return RaceSettingIconCell