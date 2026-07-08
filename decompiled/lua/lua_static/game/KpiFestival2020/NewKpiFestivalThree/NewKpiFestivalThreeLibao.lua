-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 礼包页面

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Libao")
local NewKpiFestivalThreeLibao = class("NewKpiFestivalThreeLibao", superClass)

function NewKpiFestivalThreeLibao:create( firstPageId )  
    local view = NewKpiFestivalThreeLibao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function NewKpiFestivalThreeLibao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

return NewKpiFestivalThreeLibao