local AllianceLegendGlobalRewardCell = class("AllianceLegendGlobalRewardCell", function()
        return cc.Layer:create()
    end
)

AllianceLegendGlobalRewardCell.__index = AllianceLegendGlobalRewardCell


function AllianceLegendGlobalRewardCell:create(idx)
	local cell = AllianceLegendGlobalRewardCell.new()
	Drequire("game.AllianceLegend.AllianceLegendGlobalRewardCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function AllianceLegendGlobalRewardCell:initView( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function AllianceLegendGlobalRewardCell:refreshCell( info, idx )
	self.m_idx = idx
	self.m_info = info 
	if self.m_info.showType == 0 then 
        self.ui.m_textNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rankLabel:setString(getLang("165225", self.m_info.data))
    elseif self.m_info.showType == 1 then
        self.ui.m_textNode:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)
        self.celldata = {}
        -- self.celldata["itemId"] = self.m_info.data.value.id
        -- self.celldata["num"] = self.m_info.data.value.num
        -- self.celldata["type"] = 1
        self.celldata = {
            type = 0,
            itemId = self.m_info.data.value.id,
            num = self.m_info.data.value.num,
        }
        LibaoCommonFunc.createItemInfoShow(self.celldata, self.ui.m_iconNode, 58, self.ui.m_nameLabel, self.ui.m_numLabel)
    elseif self.m_info.showType == 2 then 
    	self.ui.m_textNode:setVisible(true)
    	self.ui.m_rewardNode:setVisible(false)
    	self.ui.m_rankLabel:setString(getLang("160677",self.m_info.data))
        self.ui.m_rankLabel:setColor(cc.c3b(247, 235, 134))
    end

end


function AllianceLegendGlobalRewardCell:onTouchBegan( x,y )

end
function AllianceLegendGlobalRewardCell:onTouchEnded( x,y )

end

function AllianceLegendGlobalRewardCell:onEnter()
end

function AllianceLegendGlobalRewardCell:onExit()
end



return AllianceLegendGlobalRewardCell