-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 11:13:22
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Nafu")
local Double12_2019Nafu = class("Double12_2019Nafu", superClass)

function Double12_2019Nafu:create(data,mgrIns)
    local view = Double12_2019Nafu.new()
    local basinMgrIns = require("game.activity.Double12_2019.Double12_2019Mgr").getInstance():getBasinMgrIns()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 0)
    if view:initView(data,basinMgrIns) then

    	view:handleBg()
    	return view 
    end
end

function Double12_2019Nafu:setBasinBg(  )
	local sf = utils.getSafeSpriteFrame("db12_2019_03.png","blankFrame.png")
	self.ui.m_topBg:setSpriteFrame(sf)
end

return Double12_2019Nafu