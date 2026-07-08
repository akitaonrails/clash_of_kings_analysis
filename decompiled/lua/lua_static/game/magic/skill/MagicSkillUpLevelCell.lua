local MagicSkillUpLevelCell = class("MagicSkillUpLevelCell", function()
    return cc.Layer:create()
end)

MagicSkillUpLevelCell.__index = MagicSkillUpLevelCell
local touchDelta = 100
function MagicSkillUpLevelCell:create(idx)
    local ret = MagicSkillUpLevelCell.new()
    Drequire("game.magic.skill.MagicSkillUpLevelCell_ui"):create(ret)
    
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

function MagicSkillUpLevelCell:refreshCell(info , idx)
    if nil == info then 
        return
    end
	self.m_info = info
    dump(self.m_info , "MagicSkillUpLevelCell:refreshCell "..idx)

    self.m_itemId = self.m_info.itemId
    self.m_itemNum = self.m_info.itemNum
    --num
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_itemId))
    if tinfo == nil then
        return
    end
    self.ui.txt_num:setString(self.m_itemNum)

    --icon
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.m_itemId), self.ui.node_needImg, CCSizeMake(60, 60))

    --exp
    local info_para = tinfo:call("getPara") --string
    self.ui.m_objName:setString("+" .. self.m_info.para)

    --selected
    if self.m_info.itemSelected and tonumber(self.m_info.itemSelected) == tonumber(self.m_itemId) then
        self.ui.img_selected:setVisible(true)
    else
        self.ui.img_selected:setVisible(false)
    end
end

function MagicSkillUpLevelCell:onEnter()
    Dprint("MagicSkillUpLevelCell:onEnter")
    registerScriptObserver(self, self.refreshClickState, "magic.skill.expItemClicked")
end

function MagicSkillUpLevelCell:onExit()
    Dprint("MagicSkillUpLevelCell:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "magic.skill.expItemClicked")
end

function MagicSkillUpLevelCell:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tonumber(tbl.MagicSkillExpItemId) ~= tonumber(self.m_itemId) then
        self.ui.img_selected:setVisible(false)   
    end
end

function MagicSkillUpLevelCell:onTouchBegan(x, y)
    self.m_touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    return true
end

function MagicSkillUpLevelCell:onTouchMoved(x, y)
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function MagicSkillUpLevelCell:onTouchEnded(x, y)
    if 1 == self.m_touchType and isTouchInside(self.ui.img_bg, x, y) and not self.ui.img_selected:isVisible() then
        self.ui.img_selected:setVisible(true)

        --发送消息
        local dict = CCDictionary:create() 
        dict:setObject(CCInteger:create(tonumber(self.m_itemId)), "MagicSkillExpItemId")
        CCSafeNotificationCenter:postNotification("magic.skill.expItemClicked", dict)
    end
end


return MagicSkillUpLevelCell