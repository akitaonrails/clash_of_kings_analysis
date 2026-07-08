
local CrownUnlockCell = class("CrownUnlockCell",
    function()
        return cc.Layer:create()
    end
)
CrownUnlockCell.__index = CrownUnlockCell


function CrownUnlockCell:create()
    local ret = CrownUnlockCell.new()
    Drequire("game.crown.CrownUnlockCell_ui"):create(ret)
    return ret
end

-- "CrownUnlockCell:refreshCell+++" = {
--     "class"         = "1"
--     "crownName"     = "弗雷的皇冠I"
--     "crownSmallPic" = "30033502_crown_small_icon.png"
--     "isConditionOk" = true
--     "preClass"      = "1"
--     "preCrownId"    = "30033500"
--     "type"          = "4"
--     "index"
-- }
function CrownUnlockCell:refreshCell(info , idx)
    -- dump(info,"CrownUnlockCell:refreshCell+++",10)
    self.crownManager = require("game.crown.CrownManager")
    self.info = info
    self.ui.m_pic1Node:removeAllChildren()
    local picFrame = CCLoadSprite:call("getSF", info.crownSmallPic)
    local pic = nil
    if picFrame then
        pic = cc.Sprite:createWithSpriteFrame(picFrame)
        if pic then 
            pic:setScale(0.35)
            self.ui.m_pic1Node:addChild(pic)
        end
    end
    local clr = cc.c3b(124, 187, 148)
    if not info.isConditionOk then 
        clr = cc.c3b(255, 0, 0)
    end
    self.ui.m_nameLabel:setString(info.crownName)
    self.ui.m_myClassLabel:setColor(clr)
    self.ui.m_myClassLabel:setString(getLang("5600224", tostring(info.class))) -- 5600224 {0}阶
    self.ui.m_needClassLabel:setString("/"..getLang("5600224",tostring(info.preClass)))

    self.ui.m_yes1Sprite:setVisible(info.isConditionOk)
    self.ui.m_no1Sprite:setVisible(not info.isConditionOk)
    self.ui.m_get1Btn:setVisible(not info.isConditionOk)
end

function CrownUnlockCell:onEnter()
    
end

function CrownUnlockCell:onExit()
end

function CrownUnlockCell:onGet1Click()
    local dict = luaToDict(self.info)
    CCSafeNotificationCenter:postNotification(self.crownManager.msg_upgradeSubClass, dict)
end


return CrownUnlockCell




