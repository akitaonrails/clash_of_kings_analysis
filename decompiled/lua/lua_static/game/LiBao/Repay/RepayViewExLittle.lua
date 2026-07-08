-- 小累充界面
local superClass = Drequire("game.LiBao.Repay.RepayViewEx")
local RepayViewExLittle = class("RepayViewExLittle",superClass)

function RepayViewExLittle:create(actId)
    local view = RepayViewExLittle.new()
    view.m_actId = actId
	if view:initView() == false then
		return nil
	end
  	return view
end

function RepayViewExLittle:getMgrIns()
	local mgrIns = self.m_mgrIns
	if not mgrIns then
        mgrIns = require("game.LiBao.Repay.RepayLittleMgr").getInstance()
		self.m_mgrIns = mgrIns
	end
	return mgrIns
end

return RepayViewExLittle