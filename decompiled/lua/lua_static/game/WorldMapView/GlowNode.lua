local GlowNode = class("GlowNode", function()
    return cc.Node:create()
end)
GlowNodeOwner = GlowNodeOwner or {}
ccb["GlowNodeOwner"] = GlowNodeOwner

function GlowNode:create(size)
    local view = GlowNode.new()
    if view:initView(size) then
        return view
    end
end

function GlowNode:initView(size)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "GlowNodeLua.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("GlowNode node == nil !!!!!")
        return false
    end
	node:setScaleX(size.width / 130)
    node:setScaleY(size.height / 120)
    self:addChild(node)
	self.animationManager = ccb["GlowNodeOwner"]["mAnimationManager"]
    self.animationManager:runAnimationsForSequenceNamed("Loop")
    return true
end

return GlowNode