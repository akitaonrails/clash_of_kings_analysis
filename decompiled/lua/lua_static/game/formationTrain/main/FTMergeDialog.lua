-- @Author: jiaweiwei
-- @Date:   2020-02-07 16:02:53
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-06-22 14:21:22
--合成的确认弹框
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTMergeDialog = class('FTMergeDialog', function() return PopupBaseView:create() end)
FTMergeDialog.__index = FTMergeDialog

function FTMergeDialog:create(ftObj1, ftObj2, okCallback)
	local view = FTMergeDialog.new()
	Drequire("game.formationTrain.main.FTMergeDialog_ui"):create(view, 0)

	view:initView(ftObj1, ftObj2, okCallback)
  	return view
end

function FTMergeDialog:initView(ftObj1, ftObj2, okCallback)
	self:registerTouchFuncs()
	self.okCallback = okCallback

	local control = FormationTrainCtr:getInstance()
	local configModel = control:getConfigModel()
	local q1 = tonumber(ftObj1.baseConfig.quality)
	local q2 = tonumber(ftObj2.baseConfig.quality)
	local sumMerge = configModel:getFTSumMergeConsume(q1, q2)
	self.itemId = 0
	self.m_enough = false
	for id,num in pairs(sumMerge) do
		local itemId = tonumber(id)
		self.itemId = itemId
		local tinfo = ToolController:call("getToolInfoByIdForLua", itemId)
        if tinfo then
            local iconName = tinfo:getProperty("icon")..".png"
            local currentNum = tinfo:call("getCNT")
            local name = tinfo:call("getName")
            local pic = CCLoadSprite:createSprite(iconName)
	        if currentNum >= num then
	            self.m_enough = true
	        end
	        self.ui.m_lblNum:setString(table.concat({currentNum, '/', num}, ''))
	        CCCommonUtilsForLua:call("setSpriteMaxSize", pic, 50, true) 
        	self.ui.m_sprNode:addChild(pic)
	    end
	end
end

function FTMergeDialog:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTMergeDialog:onTouchMoved( ... )
	-- body
end

function FTMergeDialog:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTMergeDialog:onClickBtnOK(  )
	if not self.m_enough then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
	end
	if self.m_enough and self.okCallback then
		self.okCallback()
	end
	PopupViewController:call("removePopupView", self)
end

function FTMergeDialog:onClickGet(  )
	--升级需要的材料1
	Dprint("itemId--", self.itemId)
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	if view then
		PopupViewController:call("removePopupView", self)
		PopupViewController:call("addPopupView", view)
    end
end

return FTMergeDialog