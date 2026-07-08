--[[
    新手活动入口图标
    NewUserActivityIcon
]]

local NewUserActivityIcon = class("NewUserActivityIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

-- MSG_UPDATE_TIP_COUNT = "integrate_cell_refresh_tip_count"
-- MSG_UPDATE_TIP_COUNT_MAIN = "integrate_cell_refresh_tip_count_in_main_view"

function NewUserActivityIcon.create(nodeSize, contentSize)
    local view = NewUserActivityIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end

    return false
end

function NewUserActivityIcon:initView(nodeSize, contentSize)
    if not isFunOpenByKey("NewUserActivityIcon") then
        return false
    end

    self:registerEvents()
    self:setContentSize(nodeSize)
    
    local offsetY = -13
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then 
        self:addChild(bg)
        bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5 + offsetY))
    end

    local spr = CCLoadSprite:createSprite("7dayIcon.png")
    if spr then
        self:addChild(spr)
        spr:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5 + offsetY))
        spr:setScale(0.70)
    end

    local tip = cc.Node:create()
    local red = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
    local cntLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
    red:setScale(1.3)
    tip:addChild(red)
    tip:addChild(cntLabel)
    cntLabel:setPositionY(3)
    tip:setVisible(false)
    tip:setPosition(cc.p(nodeSize.width*0.8, nodeSize.width*0.8 + offsetY))
    self:addChild(tip)
    self.m_redTip = tip
    self.cntLabel = cntLabel
    self:updateRedTip()

    self:setVisible(true)

    local function delayUpdateRedTip(dt) 
        self:updateRedTip()
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(delayUpdateRedTip, 5, false)

    return true
end

function NewUserActivityIcon:onExit( )
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "NewUserActivityIcon:updateRedTipCnt")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end

end

function NewUserActivityIcon:registerEvents()
    local function updateRedTipCnt(ref)
        self:updateRedTip()
    end
    local handler = self:registerHandler(updateRedTipCnt)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "NewUserActivityIcon:updateRedTipCnt")
end

function NewUserActivityIcon:updateRedTip()
    if self.m_redTip == nil then 
        return 
    end

    local totalCnt = 0
    local allCtrler = require("game.NewUserActivity.NewUserActivityMainController").getAvailableCtrlTbl()
    local show_str = nil
    for k,v in pairs(allCtrler) do 
        if v.ctrl then 
            local cnt = v.ctrl:getTipsCount()
            if cnt then
                if type(cnt) == "string" and not show_str then
                    show_str = cnt
                elseif cnt > 0 then 
                    totalCnt = totalCnt + cnt
                end
            end
        end
    end

    if totalCnt > 0 then
        if self.m_notiPic then
            self.m_notiPic:setVisible(false)
        end
        self.cntLabel:setString(totalCnt)
        self.m_redTip:setVisible(totalCnt > 0)
    else
        if show_str then
            local isPic = string.find(show_str, ".png")
            if isPic then
                local pic_arr = string.split(show_str, "|")

                local pic_name = pic_arr[1]
                local act_name = pic_arr[2]
                if self.m_notiPic then
                    self.m_notiPic:setVisible(true)
                    self.m_notiPic:setSpriteFrame(utils.getSafeSpriteFrame(pic_name, "new_func_Icon.png"))
                else
                    local spr = utils.getSafeSprite(pic_name, "new_func_Icon.png")
                    local px,py = self.m_redTip:getPosition()
                    local pa = self.m_redTip:getParent()
                    spr:setPosition(cc.p(px - 10, py))
                    pa:addChild(spr)
                    spr.m_oriPos = cc.p(px - 10, py)

                    self.m_notiPic = spr
                end

                if act_name and self.m_notiPic then
                    if act_name == "up_down" then
                        local oriPos = self.m_notiPic.m_oriPos
                        self.m_notiPic:setPosition(oriPos)
                        self.m_notiPic:stopAllActions()
                        self.m_notiPic:runAction(utils.getUpDownAction(oriPos.x, oriPos.y+5, oriPos.y))
                    end
                end
            else
                if self.m_notiPic then
                    self.m_notiPic:setVisible(false)
                end
                self.cntLabel:setString(show_str)
                self.m_redTip:setVisible(true)
            end
        else
            if self.m_notiPic then
                self.m_notiPic:setVisible(false)
            end
            self.cntLabel:setString("")
            self.m_redTip:setVisible(false)
        end
    end
end

function NewUserActivityIcon:touchEvent()
    local view = Drequire("game.NewUserActivity.NewUserActivityMainView"):create()
    PopupViewController:addPopupInView(view)
end

function NewUserActivityIcon:onSceneChanged(sceneId)

end

return NewUserActivityIcon
