
local iconCellWidth = 52
local cellOffset = 2

local FactionRankRewardCell = class("FactionRankRewardCell", function()
	return cc.Layer:create()
end)

function FactionRankRewardCell:create()
	local view = FactionRankRewardCell.new()
	Drequire("game.NewWorld.rank.FactionRankRewardCell_ui"):create(view, 0)
	return view
end

function FactionRankRewardCell:refreshCell(info, idx)

	self.ui.m_nodeTitle:setVisible(false)
	self.ui.m_nodeReward:setVisible(false)
	self.ui.m_iconNode:removeAllChildren()

	-- 类型是1000时只显示label 
	self.itemNodeSize = self.ui.m_iconNode:getContentSize()
	local t = tonumber(info.type)
	if t == 1000 then
		self.ui.m_nodeTitle:setVisible(true)
		if info.label then
			self.ui.m_labelTitle:setString(info.label)
		else
			self.ui.m_labelTitle:setString("")
		end
	else--if t == 7 or t == 14 then
		-- 道具 装备
		--"1-1;45046821"
		self.ui.m_nodeReward:setVisible(true)
	
		if info then

			local rewardArray = string.split(info,";")

			if rewardArray[1] and rewardArray[1]~= "" then
				-- body

				if rewardArray[1] == "0-0" then
					-- body
					self.ui.m_nameLabel:setString(getLang("52248078"))
					self.ui.m_nameLabel:setColor(cc.c3b(236,220,170))
				else 
					self.ui.m_nameLabel:setString(getLang("52248079",rewardArray[1]))
					self.ui.m_nameLabel:setColor(cc.c3b(255,255,255))
				end
				
			end

			if rewardArray[2] and rewardArray[2]~= "" then
				-- body
				local rwd = GlobalData:call("getCachedRewardData", rewardArray[2])
			    local rwdData = arrayToLuaTable(rwd)

				if rwdData then
					-- body
					local rewardNum = #rwdData
					local viewSize = self.ui.m_iconNode:getContentSize()
					local scrollView = cc.ScrollView:create()
					scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
					scrollView:setClippingToBounds(true)
					scrollView:setBounceable(true)
					local c_w = 5.5 * (iconCellWidth + cellOffset)
					viewSize.width = math.min(self.itemNodeSize.width,c_w)
					scrollView:setViewSize(viewSize)
					scrollView:setContentSize(cc.size(c_w,viewSize.height))
					for i, reward in pairs(rwdData) do
						local itemNode = self:createItemNode(reward)
						local x = cellOffset + iconCellWidth * 0.5 + (i-1) * (iconCellWidth + cellOffset)
						local y = self.itemNodeSize.height * 0.5
						itemNode:setPosition(cc.p(x, y))
						scrollView:addChild(itemNode)
					end
					self.ui.m_iconNode:setContentSize( viewSize )
					self.ui.m_iconNode:addChild(scrollView)
					self.scrollView = scrollView
					
					local contentSize = self.scrollView:getViewSize()
					if  (iconCellWidth + cellOffset) * rewardNum < contentSize.width then
						scrollView:setTouchEnabled(false)
					else
						scrollView:setTouchEnabled(true)
					end
				end
                
				
			end
			
		end

		
	end
end


function FactionRankRewardCell:createItemNode(reward)
    local baseNode = cc.Node:create()
     local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
	itemkuang:setScale(0.5)
    baseNode:addChild(itemkuang)
    --CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    -- local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    -- bg:setScaleX(-1)
    -- bg:setScaleY(0.5)
    -- bg:setAnchorPoint(ccp(1, 0))
    -- bg:setColor(cc.c3b(0,0,0))
    -- bg:setPosition(ccp(-iconCellWidth / 2, -iconCellWidth / 2 + 5))
    -- baseNode:addChild(bg)
   

	local tbl = {itemId = reward.value.id, type = 0, num = 0}
	CCCommonUtilsForLua:call("createGoodsIcon", reward , iconNode, CCSize(72, 72))
    LibaoCommonFunc.createItemInfoShow(tbl, iconNode,42, nil, nil, nil, true)
	--baseNode:setScale(0.8)

	local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0, 0))
    local labelColor = reward.__added and cc.c3b(255, 255, 255) or cc.c3b(255, 255, 255)
    numLabel:setColor(labelColor)
    numLabel:setPosition(cc.p(iconCellWidth*0.5-2, -15))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
	numLabel:setString(CC_ITOA_K(tonumber(reward.value.num)))
    baseNode:addChild(numLabel)
    return baseNode
end

return FactionRankRewardCell