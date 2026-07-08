
local SkyCityShopClubInfoIcon = class("SkyCityShopClubInfoIcon", cc.Layer)


function SkyCityShopClubInfoIcon:create()
    local view = SkyCityShopClubInfoIcon.new()
	Drequire("game.SkyCity.Shop.SkyCityShopClubInfoIcon_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityShopClubInfoIcon:initView()
    
    return true
end


function SkyCityShopClubInfoIcon:refreshCell(data, idx)
    local info = {}
    info.type = data.type
    info.itemId = data.value.id
    info.itemNum = data.value.showNum
    info.value = {
        id=data.value.id,
        num=data.value.showNum
    }
    
    -- dump(info)
    if info.type == "44" or info.type == "45" then 
        --背景品质
        local ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()
        local config = ctl:findConfigById(info.itemId)

        local curQuality = 1
        if config ~= nil and config.quality ~= nil then 
            curQuality = config.quality
        end
        local bgName = ctl:getGoodBgByQuality(curQuality)
        self.ui.m_bgQuality:setDisplayFrame(CCLoadSprite:call('loadResource', bgName))
    end

    self.ui.m_iconNode:removeAllChildren()
    if not info.type then
        LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconNode, 100, self.ui.m_nameLabel, self.ui.m_numLabel,nil,true)
        return
    end
    LibaoCommonFunc.createRewardItemTouchNode({
            reward = info,
            iconNode = self.ui.m_iconNode,
            iconSize = 100,
            nameLabel = self.ui.m_nameLabel,
            numLabel = self.ui.m_numLabel,
            touchParentNode = info.touchParentNode
        })
end

return SkyCityShopClubInfoIcon