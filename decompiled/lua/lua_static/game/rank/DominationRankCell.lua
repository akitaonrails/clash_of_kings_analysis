--[[ 
    争霸排行榜单元格
    2020.6.22   Awen
 ]]
local DominationRankCell = class("DominationRankCell", function() return cc.Layer:create() end )

function DominationRankCell:create(idx)
	local view = DominationRankCell.new()
	Drequire("game.rank.DominationRankCell_ui"):create(view, 0)
	view:initView()
	return view
end

function DominationRankCell:initView()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function DominationRankCell:refreshCell(info, idx)
	-- dump(info, "DominationRankCell:refreshCell", 10)
	self.info = info

    self.ui.m_nodeIndex:setVisible(false)
    self.ui.m_sprIndex1:setVisible(false)
    self.ui.m_sprIndex2:setVisible(false)
    self.ui.m_sprIndex3:setVisible(false)
    self.ui.m_sprBgLine1:setVisible(false)
    self.ui.m_sprBgLine2:setVisible(false)

    if info.rank == "1" then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_sprIndex1:setVisible(true)
        self.ui.m_sprBgLine1:setVisible(true)
	elseif info.rank == "2" then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_sprIndex2:setVisible(true)
        self.ui.m_sprBgLine1:setVisible(true)
    elseif info.rank == "3" then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_sprIndex3:setVisible(true)
        self.ui.m_sprBgLine1:setVisible(true)
    else
        self.ui.m_sprBG1:setVisible(false)
        self.ui.m_nodeIndex:setVisible(true)
        self.ui.m_labelIndex:setString(info.rank)
        self.ui.m_sprBgLine2:setVisible(true)
    end

	local country = info.country
    -- 名字
    local regionName = CCCommonUtilsForLua:changeRegionNameForTW(country)
	self.ui.m_labelName:setString(getLang(regionName))

	-- 战力
    self.ui.m_labelPower:setString(string.format("%s%s", getLang("5800002"), CC_CMDITOA(info.score or 0)))
    
	-- 国旗
    self.ui.m_nodeIcon:removeAllChildren()
	if string.isNilOrEmpty(country) then
		country = "UN"
    end
    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(country)
    country = string.format("%s.png", newBanner)
    if CCLoadSprite:call("getSF", country) == nil then
        country = "UN.png"
    end
    local spr = CCLoadSprite:call("createSprite", country)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 94, true)
    self.ui.m_nodeIcon:addChild(spr)
end

function DominationRankCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBG, x, y) then
        self.touchPoint = cc.p(x, y)
        return true
    end
    return false
end

function DominationRankCell:onTouchMoved(x, y)
end

function DominationRankCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBG, x, y) then
		if ccpDistance(self.touchPoint, cc.p(x, y)) < 10 then 
			local params = {
				title = self.ui.m_labelName:getString(),
				info = self.info
			}
			local view = Drequire("game.rank.DominationPlayerRankView"):create(params)
            PopupViewController:addPopupInView(view)
        end
    end
end

return DominationRankCell