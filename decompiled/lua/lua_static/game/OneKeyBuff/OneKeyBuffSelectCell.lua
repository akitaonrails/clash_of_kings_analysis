OneKeyBuffSelectOwner = OneKeyBuffSelectOwner or {}
ccb["OneKeyBuffSelectOwner"] = OneKeyBuffSelectOwner

local OneKeyBuffManager = require("game.OneKeyBuff.OneKeyBuffManager")
local OneKeyBuffSelectCell = class("OneKeyBuffSelectCell", function()
    return cc.Layer:create()
end)

local touchDelta = 100

function OneKeyBuffSelectCell:create(idx)
    local ret = OneKeyBuffSelectCell.new()
    Drequire("game.OneKeyBuff.OneKeyBuffSelectCell_ui"):create(ret)
    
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

    ret.animationManager = ccb["OneKeyBuffSelectOwner"]["mAnimationManager"]
    return ret
end

function OneKeyBuffSelectCell:refreshCell(info , idx)
    if nil == info then 
        return
    end

    self.animationManager:runAnimationsForSequenceNamed("loop")
    self.ui.m_limitNodeL:setVisible(false)
    self.ui.spr_open:setVisible(true)
    self.ui.m_buyBtnNodeL:setVisible(false)
    self.m_info = info
    -- dump(self.m_info, "OneKeyBuffSelectCell:refreshCell " .. idx)
    self.ui.m_picNode1:removeAllChildren()
    if self.m_info[1] and self.m_info[1].icon then
        local img = CCLoadSprite:call("createSprite", self.m_info[1].icon .. ".png")
        self.ui.m_picNode1:addChild(img)
    end
    self.ui.m_nameLabel1:setString(getLang(self.m_info[1].buffName))
    local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(self.m_info[1].buffColor))
    self.ui.m_picBG1:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))

    local selectedTyp = self.m_info[1].type2
    self.m_selectTbl = {}

    local allTbl = OneKeyBuffManager.tempSelectTbl
    if allTbl and allTbl.statusList then
        -- dump(allTbl.statusList, "allTbl.statusListallTbl.statusList")
        for k,v in pairs(allTbl.statusList) do
            if v.statusType and tonumber(v.statusType) == tonumber(selectedTyp) then
                self.m_selectTbl = v
                break
            end
        end
    end
    if self.m_selectTbl and self.m_selectTbl.itemId then
        local toolInfo = ToolController:call("getToolInfoForLua",tonumber(self.m_selectTbl.itemId))
        local toolName = toolInfo:call("getName")
        self.ui.m_nameLabel2:setString(getLang("350039", toolName))-- 350039=已选择{0}
        self.ui.m_receiveGlow:setVisible(true)
    else
        self.ui.m_nameLabel2:setString(getLang("350038"))-- 350038=未选择
        self.ui.m_receiveGlow:setVisible(false)
    end
end

function OneKeyBuffSelectCell:onTouchBegan(x, y)
    self.m_touchType = 1
    self.m_startTouchPt = cc.p(x, y)
    return true
end

function OneKeyBuffSelectCell:onTouchMoved(x, y)
    if self.m_touchType == 1 then
        if ccpSquareDistance(self.m_startTouchPt, cc.p(x, y)) > touchDelta then
            self.m_touchType = 0
        end
    end
end

function OneKeyBuffSelectCell:onTouchEnded(x, y)
    if 1 == self.m_touchType and isTouchInside(self.ui.spr_bg, x, y) then
        Dprint("OneKeyBuffSelectCell:onTouchEnded")

        local view = Drequire("game.OneKeyBuff.OneKeyBuffSelectDetailView"):create(self.m_info)
        PopupViewController:addPopupInView(view)
    end
end

return OneKeyBuffSelectCell