local ActivityCalendarCell2 = class("ActivityCalendarCell2", cc.TableViewCell)

function ActivityCalendarCell2:create()
    -- self.m_colorOrder = ActivityCalendarCtrlInst:getColorByIdOrder()
    local cell = ActivityCalendarCell2.new()
    return cell
end

function ActivityCalendarCell2:ctor()
    Drequire("game.activity.calendar.ActivityCalendarCell2_ui"):create(self, 0)

    self:initView()
end

function ActivityCalendarCell2:initView(  )
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            if isTouchInside(self.ui.m_touchLayer, x, y) then 
                self.touchPoint = cc.p(x, y)
                return true
            end
        elseif eventType == "ended" then  
            if ccpDistance(self.touchPoint, cc.p(x, y)) > 10 then 
                return 
            end

            if not self.info then
                return
            end

            local actId = ActivityCalendarCtrlInst:findActId(self.info)
            ActivityCalendarCtrlInst:showActivityDetailView(actId)
        end
    end

    local touchBg = self.ui.m_touchLayer
    touchBg:setTouchEnabled(true)
    touchBg:setSwallowsTouches(false)
    touchBg:registerScriptTouchHandler(onTouch)
end

function ActivityCalendarCell2:getColorById( id )
    local res = self.m_colorTbl
    if not res then
        res = { 
                "calendary_green_flag_0001.png",
                "calendary_blue_flag_0001.png",
                "calendary_red_flag_0001.png",
            }
        self.m_colorTbl = res

    end

    return res[math.numInRange(id,1,#res)]
end

function ActivityCalendarCell2:refreshCell(info, idx)
    local colorId = tonumber(info.colour)
    self:setIdx(idx)

    self.info = info

    -- self:checkSelect()
    self:setIcon(info,colorId)
    self:setName(info)
end

function ActivityCalendarCell2:setIcon( info, colorId)
    local actId = ActivityCalendarCtrlInst:findActId(info)
    local icon_png = ActivityCalendarCtrlInst:getIconById(actId)
    if icon_png then
        self.ui.m_iconBg:setSpriteFrame(CCLoadSprite:loadResource(self:getColorById(colorId)))
        -- self.ui.m_iconBg:setScale(0.8)

        self.ui.m_pScale9Sprite8:setSpriteFrame(CCLoadSprite:loadResource(icon_png))
        self.ui.m_pScale9Sprite8:setScale(0.7)
    end
end

function ActivityCalendarCell2:setName( info )
    local actId = ActivityCalendarCtrlInst:findActId(info)
    local act_name = ActivityCalendarCtrlInst:getNameById(actId)
    if act_name then
        self.ui.m_nameTxt:setString(act_name)
    end
end

function ActivityCalendarCell2:checkSelect()
    if self.info.selectCb(self) then
        self:select()
    else
        self:unSelect()
    end
end

function ActivityCalendarCell2:select()
    -- self.ui.m_selectSp:setVisible(false)
end

function ActivityCalendarCell2:unSelect()
    -- self.ui.m_selectSp:setVisible(false)
end

function ActivityCalendarCell2:onEnter()
    registerScriptObserver(self, self.checkSelect, "calendar.select")
end

function ActivityCalendarCell2:onIconClick(pSender, event)
    if not self.info then
        return
    end

    local actId = ActivityCalendarCtrlInst:findActId(self.info)
    ActivityCalendarCtrlInst:showActivityDetailView(actId)
end

function ActivityCalendarCell2:onExit()
    unregisterScriptObserver(self, "calendar.select")
    local touchBg = self.ui.m_touchLayer
    touchBg:unregisterScriptTouchHandler()
end



return ActivityCalendarCell2