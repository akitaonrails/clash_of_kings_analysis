local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Libao")
local BackServerActLibao = class("BackServerActLibao", superClass)

function BackServerActLibao:create( firstPageId )  
    local view = BackServerActLibao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function BackServerActLibao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.activity.backserver.act.BackServerActMgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

return BackServerActLibao