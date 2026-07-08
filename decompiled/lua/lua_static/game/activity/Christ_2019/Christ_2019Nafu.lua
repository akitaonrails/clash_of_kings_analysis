-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-23 10:48:37
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Nafu")
local Christ_2019Nafu = class("Christ_2019Nafu", superClass)

function Christ_2019Nafu:create(data,mgrIns)
    local view = Christ_2019Nafu.new()
    local basinMgrIns = require("game.activity.Christ_2019.Christ_2019Mgr").getInstance():getBasinMgrIns()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 0)
    if view:initView(data,basinMgrIns) then

    	view:handleBg()
    	return view 
    end
end

function Christ_2019Nafu:setBasinBg(  )
	local sf = utils.getSafeSpriteFrame("christ2019_03.png","blankFrame.png")
	self.ui.m_topBg:setSpriteFrame(sf)
end

return Christ_2019Nafu