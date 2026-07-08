-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-23 10:35:11
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Libao")
local Christ_2019Libao = class("Christ_2019Libao", superClass)

function Christ_2019Libao:create( firstPageId )  
    local view = Christ_2019Libao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function Christ_2019Libao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.activity.Christ_2019.Christ_2019Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

return Christ_2019Libao