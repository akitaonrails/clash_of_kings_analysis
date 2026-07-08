DailyTaskInfoCell = class("DailyTaskInfoCell",
	function()
		return cc.Layer:create()
	end
)
DailyTaskInfoCell.__index = DailyTaskInfoCell

function DailyTaskInfoCell:create(idx)
	local view = DailyTaskInfoCell.new()
	package.loaded["game.Tavern.DailyTaskInfoCell_ui"] = nil
    Drequire("game.Tavern.DailyTaskInfoCell_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function DailyTaskInfoCell:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")

    registerTouchHandler(self)
    --self.ui.m_detail_1Label:setString("detail")
    --self.ui.m_numLabel:setString("num")
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("button_xinjia1.png")  
	--self.ui.m_pSprite13:setSpriteFrame(frame)
    return true
end

function DailyTaskInfoCell:refreshCell(info, idx)
	self.m_data = info.reward
	
	
	-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)
	-- self.ui.m_iconNode:addChild(spr)
 	if tonumber(self.m_data.type) == 7 or tonumber(self.m_data.type) == 14 then
 		local num = tonumber(self.m_data.value.num)
 		local itemId = tonumber(self.m_data.value.id)
 		local color = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "color"))
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", color))
        CCCommonUtilsForLua:call("setSpriteMaxSize", iconBg, 50, true)

        local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getIcon", tostring(itemId), CCLoadSpriteType.CCLoadSpriteType_GOODS))
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)

        self.ui.m_iconNode:addChild(iconBg)
        self.ui.m_iconNode:addChild(spr)
        self.ui.m_pSprite13:setVisible(false)
		self.ui.m_detail_1Label:setString(CCCommonUtilsForLua:call("getNameById", tostring(itemId)))
		self.ui.m_numLabel:setString("×" .. CC_CMDITOA(num))
 	else
		local num = tonumber(self.m_data.value)
		-- num = num * multi
		self.ui.m_numLabel:setString("×" .. CC_CMDITOA(num))
		local name = RewardController:call("getNameByType", self.m_data.type)
		self.ui.m_detail_1Label:setString(name)
		local picstr = RewardController:call("getPicByType", self.m_data.type)
		local pic = CCLoadSprite:call("loadResource",picstr)
		self.ui.m_pSprite13:setSpriteFrame(pic)
	end

end

function DailyTaskInfoCell:setSelect(ref)
end

function DailyTaskInfoCell:onEnter()
    --registerScriptObserver(self, self.setSelect, "dragonPreviewCell_touched")
end

function DailyTaskInfoCell:onExit()
   -- unregisterScriptObserver(self, "dragonPreviewCell_touched")
end

function DailyTaskInfoCell:onTouchBegan(x, y)
    return true
end

function DailyTaskInfoCell:onTouchMoved(x, y)
end

function DailyTaskInfoCell:onTouchEnded(x, y)
end

return DailyTaskInfoCell