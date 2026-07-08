-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-30 18:44:06

--[[
    描述:适配文字底图
]]

local adaptUIBg = class("adaptUIBg",cc.Node)
utils.adaptUIBg = adaptUIBg

function adaptUIBg:ctor(label, ...)
    assert(label)
    self.m_label = label

    local bg_res,extra_w,extra_h = ...
    bg_res = bg_res or "BG_danse02.png"
    extra_w = extra_w or 5
    extra_h = extra_h or 4
    self.m_extra_w = extra_w
    self.m_extra_h = extra_h

    cclog('bg_res name %s',bg_res)


    local pa = label:getParent()
    local pz = label:getLocalZOrder()
    pa:addChild(self,pz-1)
    label:setLocalZOrder(pz)

    local img = CCLoadSprite:call("createScale9Sprite", bg_res)
    self:addChild(img)
    self.m_img = img
    self.m_imgOriSize = img:getContentSize()

    self:refreshLayout()

    self:redirectSetFunc()
end

function adaptUIBg:redirectSetFunc(  )
    
end

function adaptUIBg:refreshLayout(  )
    local label = self.m_label
    local px,py = label:getPosition()
    local anchor = label:getAnchorPoint()
    self:setPosition(cc.p(px,py))
    self:setScaleX(label:getScaleX())
    self:setScaleY(label:getScaleY())
    
    local ts = label:getContentSize()

    local double_w,double_h = 2*self.m_extra_w,2*self.m_extra_h
    ts = cc.size(math.max(ts.width + double_w,self.m_imgOriSize.width),math.max(ts.height + double_h,self.m_imgOriSize.height))

    local dx,dy = self.m_extra_w / ts.width, self.m_extra_h / ts.height
    local an_p = cc.p(math.numInRange(anchor.x,0+dx,1-dx),math.numInRange(anchor.y,0+dy,1-dy))
    self.m_img:setAnchorPoint(an_p)
    self.m_img:setContentSize(ts)
end

return adaptUIBg