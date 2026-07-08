-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-10 12:05:09

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Shop")
local Double12_2019Shop = class("Double12_2019Shop",superClass)

function Double12_2019Shop:getShopMgrIns(  )
    return require("game.activity.Double12_2019.Double12_2019Mgr").getInstance():getShopMgrIns()
end

function Double12_2019Shop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("db12_2019_01.png","blankFrame.png")
    self.m_adPic1:setSpriteFrame(sf)
end

return Double12_2019Shop

