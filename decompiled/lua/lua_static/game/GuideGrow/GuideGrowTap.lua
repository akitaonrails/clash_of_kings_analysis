--新手引导变强功能 二级功能按钮
local GuideGrowCtl = require("game.GuideGrow.GuideGrowCtl").getInstance()
local GuideGrowTap = class("GuideGrowTap", function()
    return CCTableViewCell:new() 
end)
local GuideGrowTapIcon = class("GuideGrowTapIcon", cc.Layer)
local LINE_NUM = 5
local ICON_SIZE = {160, 135}

function GuideGrowTap:create(size)
    local view = GuideGrowTap.new()
    view:initCell(size)
    return view
end
function GuideGrowTap:initCell(size)
   self.size = size
   self:setContentSize(size)
end

function GuideGrowTap:refreshCell( ids ,idx)
    for i,id in ipairs(ids) do
        local tapConfig = GuideGrowCtl:getGuideGrowTabConfigById(id)
        if not self.nodeIcon then
            self.nodeIcon = {}
        end
        if not self.nodeIcon[i] then
            local icon = GuideGrowTapIcon:create()
            self:addChild(icon)
            local x = (i-1)%LINE_NUM * ICON_SIZE[1]
            local y = self.size.height - (math.floor((i-1)/LINE_NUM) + 1) * ICON_SIZE[2]
            icon:setPosition(ccp(x,y))
            self.nodeIcon[i] = icon
            
        end
        self.nodeIcon[i]:setVisible(true)
        self.nodeIcon[i]:refresh(tapConfig)
    end

    for i=#ids+1,10 do
       if  self.nodeIcon[i] then
            self.nodeIcon[i]:setVisible(false)
       end
    end
end

function GuideGrowTap:onEnter()
    
end

function GuideGrowTap:onExit()
   
end

--GuideGrowTapIcon----------------------
function GuideGrowTapIcon:create()
    local view = GuideGrowTapIcon.new()
    utils.getExtendClass( "Template_ui" ):create(view,"GuideGrowTapIcon.ccbi",0,nil,true,{})
    view:registerTouch()
    view:setAnchorPoint(ccp(0,0))
    return view
end
function GuideGrowTapIcon:refresh(v)
    GuideGrowCtl:setCellUI({
        uiPic = self.ui.m_sprIcon,
        uiName = self.ui.m_lbName,
        config = v
    })
    self.ui.m_sprSelect:setVisible(v.isSelect)
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprIcon, 86, true)
    local red = GuideGrowCtl:getTapRed(v.id)
    self.ui.m_sprRed:setVisible(red > 0)
    self.tapId = v.id
    if  LUA_DEBUG == 1 then
        self.ui.m_lbtest:setString(v.id)
    end
    local color = v.isSelect and cc.c3b(236,220,202) or cc.c3b(159,143,109)
    self.ui.m_lbName:setColor(color)
end
function GuideGrowTapIcon:registerTouch(  )
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end


function GuideGrowTapIcon:onTouchBegan( x,y )
    if  touchInside( self, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false

end
function GuideGrowTapIcon:onTouchEnded(x,y)
    if not  touchInside( self, x, y) then
      return
    end
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    --选中按钮
    CCSafeNotificationCenter:postNotification( "GuideGrowTapIcon_select",CCString:create(self.tapId))
end
return GuideGrowTap
