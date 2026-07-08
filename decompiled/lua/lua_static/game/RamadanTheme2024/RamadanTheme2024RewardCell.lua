
local SpuerClass = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell")
local RamadanTheme2024RewardCell = class("RamadanTheme2024RewardCell", SpuerClass)

function RamadanTheme2024RewardCell:create()
	local view = RamadanTheme2024RewardCell.new()
	Drequire("game.FestivalActivities.FestivalActivitiesRewardCell_ui"):create(view, 0)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end


function RamadanTheme2024RewardCell:refreshCell(info, idx)
	if not info.type then
	  
	   LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 80, nil,  self.ui.m_iconNumLabel, nil, true)
	  -- self.ui.m_iconNumLabel:setString("x"..info.boxProgressReward)
	   if info.double and info.double == 1 then
			self.ui.m_iconNumLabel:setString("x"..info.num)
			self.ui.m_doubleIcon:setVisible(true)
			self.ui.m_doubleIcon:setScale(1.2)
			if info.doubleIcon then
				self.ui.m_doubleIcon:setSpriteFrame(CCLoadSprite:call("loadResource", info.doubleIcon))
			end
	   else
			self.ui.m_doubleIcon:setVisible(false)
			self.ui.m_doubleIcon:setScale(1)
	   end
	   return
	end
	self.super.refreshCell(self,info,idx)
	if tonumber(info.value.num) <= 0 then
		self:setGray(self.ui.m_iconSpNode)
	end
end

function RamadanTheme2024RewardCell:setGray( node )
    -- body
      local spritebg =node:getChildByTag(GOODS_BG_TAG)
      local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
      if spritebg then
         CCCommonUtilsForLua:call("setSpriteGray", spritebg, true)
      end

      if spriteicon then
          CCCommonUtilsForLua:call("setSpriteGray", spriteicon, true)
      end
end
return RamadanTheme2024RewardCell