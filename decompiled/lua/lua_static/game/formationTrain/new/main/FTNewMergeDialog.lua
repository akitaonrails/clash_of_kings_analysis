-- @Author: yanwei
-- @Date: 2020-11-30 16:34:20
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-30 16:35:09
-- 合成二次确认
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTNewMergeDialog = class('FTNewMergeDialog', function() return PopupBaseView:create() end)
FTNewMergeDialog.__index = FTNewMergeDialog

function FTNewMergeDialog:create(ftObj1, ftObj2, okCallback)
	local view = FTNewMergeDialog.new()
	Drequire("game.formationTrain.new.main.FTNewMergeDialog_ui"):create(view, 0)

    if view:initView(ftObj1, ftObj2, okCallback) then
        return view
    end
end

function FTNewMergeDialog:initView(ftObj1, ftObj2, okCallback)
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
    local res = self:checkVisible()
    if res and self.m_enough then
        --不提示
        if self.okCallback then
            self.okCallback()
        end
        return false
    end
    return true
end

function FTNewMergeDialog:checkVisible()
    -- 不在提示的显示
    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    local saveTime = CCUserDefault:sharedUserDefault():getIntegerForKey("MagicLuckDrawTip" .. uid)
    local result = saveTime == tomorrowTime
    self.ui.m_selectSp:setVisible(result)
    return result
end

function FTNewMergeDialog:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function FTNewMergeDialog:onTouchMoved( ... )
	-- body
end

function FTNewMergeDialog:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end

function FTNewMergeDialog:onClickSet()
    local visible = not self.ui.m_selectSp:isVisible()
    self.ui.m_selectSp:setVisible(visible)

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if visible then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey("MagicLuckDrawTip" .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("MagicLuckDrawTip" .. uid, 0)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function FTNewMergeDialog:onClickBtnOK(  )
	if not self.m_enough then
		LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
	end
	if self.m_enough and self.okCallback then
		self.okCallback()
	end
	PopupViewController:call("removePopupView", self)
end

function FTNewMergeDialog:onClickGet(  )
	--升级需要的材料1
	Dprint("itemId--", self.itemId)
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)
	if view then
		PopupViewController:call("removePopupView", self)
		PopupViewController:call("addPopupView", view)
    end
end

return FTNewMergeDialog