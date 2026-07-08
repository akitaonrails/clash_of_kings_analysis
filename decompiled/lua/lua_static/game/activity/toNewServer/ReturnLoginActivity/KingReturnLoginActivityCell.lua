-------------------------------------------- ActivityPageCell Start --------------------------------------------
local KingReturnLoginActivityCell = class("KingReturnLoginActivityCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function KingReturnLoginActivityCell:create(idx)
    local ret = KingReturnLoginActivityCell.new()
    Drequire("game.activity.ActivityPage.ActivityPageCell_ui"):create(ret)
    ret.iconSize = ret.ui.m_iconSize:getContentSize()
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function KingReturnLoginActivityCell:refreshCell(info , idx)
    self.m_info = info
    dump(self.m_info, "KingReturnLoginActivityCell:refreshCell info is: ")
    local activityId = self.m_info.id
    local getActObj = ActivityController:call("getActObj", activityId)
    if not getActObj then
        return
    end

    self.ui.m_nameLabel:setString(getActObj:getProperty("name"));
    local desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "desc_info")
    self.ui.m_infoTTF:setString(getLang(desc_info))

    local endTime = tonumber(getActObj:getProperty("endTime"))
    if endTime > 0 then
        self.ui.m_timeNode:setVisible(true)
    else
        self.ui.m_timeNode:setVisible(false)
    end

    -- local nameBGSpf = CCLoadSprite:call("getSF", "506biaoti.png")
    -- if not nameBGSpf then
    --     self.ui.m_nameLabel:setColor(cc.c3b(33,22,33))
    -- end

    local frame = getActObj:call("getAdFrame")
    if not frame then
        frame = CCLoadSprite:call("loadResource", "yue_ka.png")
        -- self.ui.m_nameLabel:setColor(cc.c3b(33,22,33))
    end
    if frame then
        self.ui.m_icon:setSpriteFrame(frame)

        local frame = self.ui.m_icon:getSpriteFrame()
        local rote = frame:isRotated()
        local oriRect = frame:getRect()

        local posOffsetX = tonumber(CCCommonUtilsForLua:getPropById(info.id, "posX")) or 0
        local posOffsetY = tonumber(CCCommonUtilsForLua:getPropById(info.id, "posY")) or 0
        -- local mFP = tonumber(CCCommonUtilsForLua:getPropById(self.id, "merge_flip")) or 0

        local posx = oriRect.x
        local posy = oriRect.y
        local scale = 1
        local showSize = cc.size(self.iconSize.width, self.iconSize.height)
        if oriRect.width < showSize.width or oriRect.height < showSize.height then
            scale = math.max(showSize.height/oriRect.height, showSize.width/oriRect.width)
            showSize = cc.size(showSize.width/scale, showSize.height/scale)
        end
        local offsetWidth = oriRect.width - showSize.width
        local offsetHeight = oriRect.height - showSize.height
        if posOffsetX == 0 and posOffsetY == 0 then
            if rote == false then
                posx = posx + (offsetWidth) * 0.5
                posy = posy + (offsetHeight) * 0.5
            else
                posy = posy + (offsetWidth) * 0.5
                posx = posx + (offsetHeight) * 0.5
            end
        else
            if rote == false then
                posx = posx + posOffsetX
                posy = posy + posOffsetY
            else
                posx = posx + offsetHeight - posOffsetY
                posy = posy + posOffsetX
            end
        end

        self.ui.m_icon:setTextureRect(cc.rect(posx, posy, showSize.width, showSize.height), rote, showSize)
        self.ui.m_icon:setScale(scale)
    else
        self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", "506huodong1.png"))
        self.ui.m_icon:setScale(1)
    end
    self:update(0)
end

function KingReturnLoginActivityCell:onEnter()
    dump("KingReturnLoginActivityCell:onEnter !~~~~~~~~~~~~~~`")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function KingReturnLoginActivityCell:onExit()
    dump("KingReturnLoginActivityCell:onExit !~~~~~~~~~~~~~~`")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function KingReturnLoginActivityCell:getEndTimeForActivity(activityId)
    local getActObj = ActivityController:call("getActObj", activityId)
    if not getActObj then return false end
    local endTime = tonumber(getActObj:getProperty("endTime"))
    local res = getTimeStamp() > endTime

    return res
end

function KingReturnLoginActivityCell:update(dt)
    local Obj = ActivityController:call("getActObj", self.m_info.id)
    if Obj then
        self.ui.m_timeLabel1:setString(Obj:call("getGameTickStr"))
    end
end

function KingReturnLoginActivityCell:onTouchBegan(x, y)
    -- self.touchMoved = false
    self.touchType = nil
    if isTouchInsideVis(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_touchNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchType = 1
        return true
    end

    return false
end

function KingReturnLoginActivityCell:onTouchMoved(x, y)
    -- dump(" KingReturnLoginActivityCell:onTouchMoved ~~~~~ ")
    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end

function KingReturnLoginActivityCell:onTouchEnded(x, y)
    if self.touchType == 1 then
        if self.m_info.id == "57398" then
            -- 王者归来专属单笔充值
            local params = {
                cmdName = "luckyreturn.singlepaydata",
                activityId = self.m_info.id,
                helpTipDailog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_info.id, "para1"),
            }
            local view = Drequire("game.activity.OneRecharge.OneRechargeView"):create(params)
            PopupViewController:addPopupInView(view)
        elseif self.m_info.id == "57397" then
            -- 王者归来专属节日狂欢
            local view = Drequire("game.activity.toNewServer.ReturnLoginActivity.KingReturnLoginActivityFestStoreView"):create({
                    activityId = self.m_info.id,
                })
            PopupViewController:addPopupInView(view)

        end
    end
end



-------------------------------------------- KingReturnLoginActivityCell End --------------------------------------------

return KingReturnLoginActivityCell