-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 10:50:56
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Libao")
local Double12_2019Libao = class("Double12_2019Libao", superClass)

function Double12_2019Libao:create( firstPageId )  
    local view = Double12_2019Libao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function Double12_2019Libao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.activity.Double12_2019.Double12_2019Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

return Double12_2019Libao