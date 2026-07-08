-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-23 10:48:59

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Shop")
local Christ_2019Shop = class("Christ_2019Shop",superClass)

function Christ_2019Shop:getShopMgrIns(  )
    return require("game.activity.Christ_2019.Christ_2019Mgr").getInstance():getShopMgrIns()
end

function Christ_2019Shop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("christ2019_01.png","blankFrame.png")
    self.m_adPic1:setSpriteFrame(sf)
end

return Christ_2019Shop

