-- @Author: tangwen
-- @Date:   2019-06-06 14:03:14
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:29
local TimeTreasurePreviewCell = class("TimeTreasurePreviewCell", cc.TableViewCell)
local mgrInst = require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance()

function TimeTreasurePreviewCell:ctor()
end
   

function TimeTreasurePreviewCell:create()
    local view = TimeTreasurePreviewCell.new()
    Drequire("game.activity.TimeTreasure.TimeTreasurePreviewCell_ui"):create(view, 0)
    if view:initView() then return view end
end

function TimeTreasurePreviewCell:onEnter()

end

function TimeTreasurePreviewCell:onExit()
  
end

function TimeTreasurePreviewCell:initView()

    return true
end

function TimeTreasurePreviewCell:refreshCell( info,idx )
	local gemIndex = tonumber(info.treasureState) + 1
	local boxPng = mgrInst:getBoxPng(gemIndex)
	local sf = utils.getSafeSpriteFrame(boxPng,"blankFrame.png")
	self.ui.m_boxpng:setSpriteFrame(sf)

	self.ui.m_rwdRoot:removeAllChildren()
	local n1 = utils.getMultiRewardNode(info.rewardArray,{540,"icon_kuang.png",
	        64,100,1,{cc.c3b(255, 255, 255),18} , 6})
	self.ui.m_rwdRoot:addChild(n1)
	-- n1:setBounceable(false)
	self.ui.m_boxname:setString(mgrInst:getBoxName(gemIndex))
end


return TimeTreasurePreviewCell