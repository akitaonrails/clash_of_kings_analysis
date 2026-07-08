-- 天空之境-岛屿选择页的岛
local TheHeavensIsLandChooseNode = class("TheHeavensIsLandChooseNode",
    function()
        return cc.Layer:create()
    end
)

TheHeavensIsLandChooseNode.__index = TheHeavensIsLandChooseNode

function TheHeavensIsLandChooseNode:create(index)
    local ret = TheHeavensIsLandChooseNode.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"TheHeavensIsLandChooseNode.ccbi",0,nil,true, {"onClickLandInfo"})
	if ret:initView(index) then
		return ret
    end
    return nil
end

function TheHeavensIsLandChooseNode:initView(index)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	self.m_idx = index
	if self.m_idx == 1 then 
		LuaScriptGuideController:getInstance():addUI("SkyExplore_Island_1", self.ui.m_landBtn)     
	end
    return true
end

function TheHeavensIsLandChooseNode:refreshNode(landCfg, landTimeCfg)
	self.curLandId = landCfg.id
	self.landTimeCfg = landTimeCfg
    self.ui.m_lbName:setString(getLang(landCfg.name))
	local frame = CCLoadSprite:call("getSF", landCfg.icon_choose .. ".png" )
	if frame then
		self.ui.m_landSpr:setSpriteFrame(frame)
	end
	self.ui.m_timeNode:setVisible(false)

	--活动倒计时
	if landTimeCfg then
		local state,endTime = self.thCtrl:getConfigState(landTimeCfg)
		if state ~= 3 then
			local now = WorldController:call("getInstance"):call("getTime")
			utils.attachCDForLabel( self.ui.m_lbTime, endTime)
		end
		self.ui.m_timeNode:setVisible(state ~= 3)
		self.ui.m_lockIcon:setVisible(state == 0)
		self.ui.m_timeIcon:setVisible(state == 1 or state == 2)
		CCCommonUtilsForLua:setSpriteGray(self.ui.m_landSpr, state == 0)
	end
end

function TheHeavensIsLandChooseNode:onClickLandInfo(pSender, event) 
	if self.landTimeCfg then
		local state,endTime = self.thCtrl:getConfigState(self.landTimeCfg)
		if state == 0 or state == 2 then
			return
		end
	end
    local view = Drequire("game.TheHeavens.TheHeavensIslandDetailView"):create({islandId=self.curLandId})
    PopupViewController:addPopupView(view)
end

return TheHeavensIsLandChooseNode
