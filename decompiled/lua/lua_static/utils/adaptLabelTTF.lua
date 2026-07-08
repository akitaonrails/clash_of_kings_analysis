-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-31 10:58:31

--[[
    描述:通过滑动适配文字
    @param1:str ,初始string
    @param2:str ,初始size
    @param3:str ,字体定义
]]

local adaptLabelTTF = class("adaptLabelTTF",cc.Node)
utils.adaptLabelTTF = adaptLabelTTF

function adaptLabelTTF.create(str,initSize,fc_cfg)
    local ret = adaptLabelTTF.new()
    ret:initWithParam(str,initSize,fc_cfg)
    return ret
end

function adaptLabelTTF.attachToLabel( label, str,initSize,fc_cfg)
    label:setString(str)
    initSize = initSize or label:getContentSize(  )
    local adaptLabel = adaptLabelTTF.create(str,initSize,fc_cfg)
    local pa = label:getParent()
    local sx,sy = label:getScaleX(),label:getScaleY()
    local zo = label:getLocalZOrder(  )
    local px,py = label:getPosition(  )
    local an_p = label:getAnchorPoint(  )
    local ax,ay = an_p.x,an_p.y

    local dx,dy = 0.5 - ax , 1 - ay
    px = px + dx * initSize.width
    py = py + dy * initSize.height

    adaptLabel:setPosition( cc.p(px,py) )
    adaptLabel:setScaleX( sx )
    adaptLabel:setScaleY( sy )
    adaptLabel:setLocalZOrder( zo )
    pa:addChild(adaptLabel)

    label:setVisible( false )
    return adaptLabel
end

function adaptLabelTTF:initWithParam(str,initSize,fc_cfg)
    self.m_initSize = initSize
    self:setAnchorPoint(cc.p(0.5,1))

    local tn = cc.ScrollView:create()
    tn:setViewSize(initSize)
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)
    tn:setPosition(cc.p(-initSize.width/2,-initSize.height))
    self:addChild(tn)
    self.m_scroll = tn

    fc_cfg = fc_cfg or {cc.c3b(255,255,255),20}
    local fc,fs = unpack(fc_cfg)
    self.m_fs = fs
    local innerTxt = nil
    innerTxt = cc.LabelTTF:create(str or "", "Helvetica", fs)
    self.m_innerTxt = innerTxt
    innerTxt:setColor(fc)
    innerTxt:setAnchorPoint(cc.p(0.5,1))
    innerTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    innerTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    innerTxt:setDimensions(cc.size(initSize.width,0))

    tn:addChild(innerTxt,2)
    self:adaptSize()
end

function adaptLabelTTF:setString( str )
    self.m_innerTxt:setDimensions(cc.size( self.m_initSize.width,0))
    self.m_innerTxt:setString(str)
    self:adaptSize()
end

function adaptLabelTTF:adaptSize(  )
    local ts = self.m_innerTxt:getContentSize()
    self.textHeight = ts.height
    local th = math.max(self.m_initSize.height,ts.height)
    self.m_scroll:setContentSize(cc.size(self.m_initSize.width,th))
    local tc1 = self.m_scroll:getChildren()[1]
    tc1:setPositionY(self.m_initSize.height - th)
    self.m_innerTxt:setDimensions(cc.size( self.m_initSize.width,th))
    self.m_scroll:setBounceable(ts.height > self.m_initSize.height)
end

function adaptLabelTTF:getInnerTxt(  )
    return self.m_innerTxt
end

function adaptLabelTTF:getInnerScroll()
    return self.m_scroll
end

function adaptLabelTTF:getTextHeight()
    return self.textHeight
end

function adaptLabelTTF:getInitSize()
    return self.m_initSize
end

return adaptLabelTTF