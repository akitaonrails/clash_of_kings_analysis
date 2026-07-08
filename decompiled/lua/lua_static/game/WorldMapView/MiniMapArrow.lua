local MiniMapArrow = class("MiniMapArrow", cc.Node)

ccb["UIMAPArrow4Lua"] = UIMAPArrow4Lua or {}

function MiniMapArrow:ctor()
    CCBLoadFile("UIMAPArrow4Lua", self)
    self.animManager = ccb["UIMAPArrow4Lua"]["mAnimationManager"]
end

function MiniMapArrow:onEnter()
    self.animManager:runAnimationsForSequenceNamed("Loop")
end

function MiniMapArrow:onExit()

end

return MiniMapArrow