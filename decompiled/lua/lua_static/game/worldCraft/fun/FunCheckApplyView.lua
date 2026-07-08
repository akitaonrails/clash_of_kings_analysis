local FunCheckApplyView = class("FunCheckApplyView", Drequire("game.worldCraft.match.CheckApplyView"))

function FunCheckApplyView:create()
    return FunCheckApplyView.new()
end

function FunCheckApplyView:reqData()
    self.ctrl:reqApplyList(true)
end

function FunCheckApplyView:doAgreeApply(uuid)
    self.ctrl:agreeApply(uuid, true)
end

function FunCheckApplyView:refuseApply(uuid)
    self.ctrl:refuseApply(uuid, false, true)
end

function FunCheckApplyView:onClickRefuseAll()
    self.ctrl:refuseApply("", true, true)
end

return FunCheckApplyView