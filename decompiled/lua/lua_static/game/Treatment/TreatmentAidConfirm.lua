-- 援助复活确认
local TreatmentAidConfirm = class('TreatmentAidConfirm', PopupBaseView)
local mulNum = 5

function TreatmentAidConfirm:ctor(viewSize)
	Drequire("game.Treatment.TreatmentAidConfirm_ui"):create(self,0,viewSize)
	self.ctrl = require("game.Treatment.TreatmentCtl").getInstance()
end

function TreatmentAidConfirm:create(param)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    local view = TreatmentAidConfirm.new()
	if view:initView(param) then 
    	return view 
    end
end

function TreatmentAidConfirm:initView(param)
	self.m_param = param
	self.treatmentInfo = param.treatmentInfo
	local info = param.rankInfo
	self.rankInfo = info
	self.isFacadeUser = info.isFacadeUser == true
	
	self.ui.m_headNode:removeAllChildren()
	local pic = info.pic
	if not pic or pic == "0" then
		pic = "g044.png"
	else
		pic = pic .. ".png"
	end
	local picfraId = info.picfraId or ""
	local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 100)
	self.ui.m_headNode:addChild(head)
	self.ui.m_lbName:setString(info.name)
	local serverId = info.serverId or ""
	local kingdomStr = string.format("%s#%s", getLang("105047"), serverId)
	if self.isFacadeUser then
		kingdomStr = string.format("%s#%s", getLang("105047"), serverId)
	end
	self.ui.m_lbKingdom:setString(kingdomStr)
	local numStr = self.isFacadeUser and getLang("115822") or CC_CMDITOA(info.total)
	self.ui.m_lbDamage:setString(getLang("52661622")..numStr)
	
	for index = 1, 2 do
		local btnIcon = self.ui["m_iconBtn"..index]
		if sf then
			btnIcon:setSpriteFrame(sf)
		end
		CCCommonUtilsForLua:call("setSpriteMaxSize", btnIcon, 40, true)
	end
	self:updateView()

	registerTouchHandler(self)
	return true
end

function TreatmentAidConfirm:updateView()
	local times = self.rankInfo.time
	local totalTimes = self.rankInfo.timeMax
	local per = times / totalTimes
	per = per > 1 and 1 or per
	local totalTimesStr = self.isFacadeUser and getLang("115822") or totalTimes
	local num = string.format("%s/%s", times, totalTimesStr)
	self.ui.m_proLabel:setString(num)
	self.ui.m_proSprite:setScaleX(per)

	local showCostLb = self.m_param.showCostLb
	if not showCostLb then
		showCostLb = true
	end
	local count = self.ctrl:getPotionNum()
	self.recoverX = self.m_param.rankData and atoi(self.m_param.rankData.recoverX) or 1
	for index = 1, 2 do
		local num = index==1 and 1 or mulNum
		self.ui["m_lbBtnName"..index]:setString(getLang("52661623",num))
		local costNum = index==1 and self.recoverX or self.recoverX*mulNum
		self.ui["m_lbCost"..index]:setString(costNum)
		self.ui["m_lbCost"..index]:setVisible(showCostLb)
		self.ui["m_supportBtn"..index]:setEnabled(count>=costNum)
	end

	local desc = getLang("52661616")
	local iconStr = self.ctrl:getCostItemPic(self.treatmentInfo.viewTreatmentType)
	self.ctrl:addAndUpdOwnNode({baseNode=self.ui.m_numNode,icon = iconStr,iconMaxSize=45,desc=desc,count=count,descFontSize=18})
end

function TreatmentAidConfirm:onClickSupport(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local tag = pSender:getTag()
	local num = tag==1 and 1 or mulNum
	self:reqAidReviveSupport({num=num,uid=self.rankInfo.uid,isFacadeUser=self.isFacadeUser})
end

-- 援助复活n次
function TreatmentAidConfirm:reqAidReviveSupport(param, callBack)
	local toUid = param.uid or ""
	local isFacadeUser = param.isFacadeUser
	local cmdname = 'clashCivilizationPotion.aid'
	if self.treatmentInfo.viewTreatmentType == 2 then
		cmdname = "throneFight2026.aid"
	end
    local params = {{"num", CCInteger:create(param.num)},{"toUid", CCString:create(toUid)},{"facade", CCBool:create(isFacadeUser)}}
    utils.requestServer(cmdname, params, nil, function ( tbl )
		if tbl.flag == "1" then
			local infoDic = tbl.infoDic
			if infoDic and infoDic.toUid == toUid then
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661629", infoDic.num))
			end
			self.rankInfo.time = tbl.time
			self.ctrl:setPotionNum(tbl.potion)
			self:updateView()
		end
		gNotifierCenter:trigger("TreatmentAid_refreshpotionNum",tbl)
        if callBack then
            callBack(tbl)
        end
	end)
end

function TreatmentAidConfirm:onCloseButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end 

function TreatmentAidConfirm:onTouchBegan( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		return true
	end
	return false
end

function TreatmentAidConfirm:onTouchEnded( x,y )
	if not touchInside(self.ui.m_touchNode, x, y) then
		self:onCloseButtonClick()
	end
end

return TreatmentAidConfirm