-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-14 13:08:43
local TimeTreasureView = class("TimeTreasureView", PopupBaseView, utils.getExtendClass("adaptPadClass"), utils.getExtendClass("adaptXSBottomClass"))

local GemClass = class("GemClass",cc.Node)

local GemIndex = require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance():getGemIndex()

local function safe_gemIndex( gemIndex )
	return math.min(gemIndex,GemIndex.Golden)
end

function GemClass:ctor( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	self.m_gemIndex = gemIndex
	
	-- 
	local defalt_spr = utils.getSafeSprite("ttr0004_21185.png","blankFrame.png")
	self:addChild(defalt_spr)
	self.m_defalut_spr = defalt_spr

	local rota = GemClass.getWhiteRotate(gemIndex)
	defalt_spr:setRotation(rota)

	local active_png = GemClass.getActivePng(gemIndex)
	local active_spr = utils.getSafeSprite(active_png,"blankFrame.png")
	self:addChild(active_spr)
	self.m_active_spr = active_spr

	local anim = utils.createSpine("TimeTTrAnima_face_out1")
	self:addChild(anim)
	self.m_anima = anim
end

function GemClass:playShine( actName )
	self.m_anima:setToSetupPose()
	if actName == 'None' then
		self.m_anima:setVisible(false)
		self.m_active_spr:setVisible(false)
	else
		local actname_cfg = GemClass.getActName(self.m_gemIndex)
		self.m_anima:setVisible(true)
		self.m_active_spr:setVisible(true)
		if actName == "idle" then
			self.m_anima:setAnimation(0, actname_cfg[2], true)
		elseif actName == "boom_idle" then
			self.m_anima:setAnimation(0, actname_cfg[1], false)
			local act_tag = 100
			if self:getActionByTag(act_tag) then
				self:stopActionByTag(act_tag)
			end

			local tact = utils.getDelayAction(1.5,function (  )
				self.m_anima:setAnimation(0, actname_cfg[2], true)
			end)
			tact:setTag(act_tag)
			self:runAction(tact)
		end
	end
end

function GemClass.getWhiteRotate( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	local rota = GemClass.m_rota
	if not rota then
		rota = {
			[GemIndex.White] = 0,
			[GemIndex.Green] = -125,
			[GemIndex.Blue] = -60,
			[GemIndex.Purple] = -180,
			[GemIndex.Orange] = -300,
			[GemIndex.Golden] = -417,
		}
		GemClass.m_rota = rota
	end
	return rota[gemIndex]
end

function GemClass.getActivePng( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	local activePng = GemClass.m_activePng
	if not activePng then
		activePng = {
			[GemIndex.White] = "ttr0004_21185.png",
			[GemIndex.Green] = "ttr0005_21186.png",
			[GemIndex.Blue] = "ttr0001_21182.png",
			[GemIndex.Purple] = "ttr0000_21181.png",
			[GemIndex.Orange] = "ttr0002_21183.png",
			[GemIndex.Golden] = "ttr0003_21184.png",
		}
		GemClass.m_activePng = activePng
	end
	return activePng[gemIndex]
end

function GemClass.getActName( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	local actName = GemClass.m_actName
	if not actName then
		actName = {
			[GemIndex.White] 	= {'stone_white_bomb', 'stone_white_loop'},
			[GemIndex.Green] 	= {'stone_green_bomb', 'stone_green_loop'},
			[GemIndex.Blue] 	= {'stone_blue_bomb', 'stone_blue_loop'},
			[GemIndex.Purple] 	= {'stone_purple_bomb', 'stone_purple_loop'},
			[GemIndex.Orange] 	= {'stone_orange_bomb','stone_orange_loop'},
			[GemIndex.Golden] 	= {'stone_yellow_bomb', 'stone_yellow_loop'},
		}
		GemClass.m_actName = actName
	end
	return actName[gemIndex]
end

BoxClass = class("BoxClass",cc.Node)
function BoxClass:ctor( gemIndex,nameLabel )
	self.m_nameLabel = nameLabel
	self:setGemIndex(gemIndex)
end

function BoxClass:setGemIndex( gemIndex )
	if self.m_gemIndex == gemIndex then
		return
	end
	gemIndex = safe_gemIndex(gemIndex)
	gemIndex = math.numInRange(gemIndex,GemIndex.White,GemIndex.Golden)
	self.m_gemIndex = gemIndex
	-- local animaNode = self.m_animaNode
	local frameName = BoxClass.getActivePng(self.m_gemIndex)
	local default_png = "blankFrame.png"
	if not self.m_hadInit then
		self.m_hadInit = true
		local active_spr = utils.getSafeSprite(frameName,default_png)
		self:addChild(active_spr)
		self.m_active_spr = active_spr

		local animaNode = utils.createSpine("TimeTTrAnima_face")
		self:addChild(animaNode)
		self.m_animaNode = animaNode
	else
		local sf = utils.getSafeSpriteFrame(frameName,default_png)
		self.m_active_spr:setSpriteFrame(sf)
	end
	self.m_animaNode:setToSetupPose()
	local actname_cfg = BoxClass.getActName( self.m_gemIndex )
	self.m_animaNode:setAnimation(0, actname_cfg[1], true)
	self.m_nameLabel:setString(BoxClass.getBoxName(self.m_gemIndex))
end

function BoxClass.getActivePng( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	return require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance():getBoxPng(gemIndex)
end

function BoxClass.getActName( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	local actName = BoxClass.m_actName
	if not actName then
		actName = {
			[GemIndex.White] 	= {'box_white_glow'},
			[GemIndex.Green] 	= {'box_green_glow'},
			[GemIndex.Blue] 	= {'box_blue_glow'},
			[GemIndex.Purple] 	= {'box_purple_glow'},
			[GemIndex.Orange] 	= {'box_orange_glow'},
			[GemIndex.Golden] 	= {'box_yellow_glow'},
		}
		BoxClass.m_actName = actName
	end
	return actName[gemIndex]
end

function BoxClass.getBoxName( gemIndex )
	gemIndex = gemIndex or GemIndex.White
	gemIndex = safe_gemIndex(gemIndex)
	return require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance():getBoxName(gemIndex)
end

function TimeTreasureView:ctor()
end
   

function TimeTreasureView:create(data)
	CCLoadSprite:call("loadDynamicResourceByName", "TimeTTr_face")
    local view = TimeTreasureView.new()
    Drequire("game.activity.TimeTreasure.TimeTreasureView_ui"):create(view, 0)
    if view:initView(data) then return view end
end

function TimeTreasureView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.ui.m_titleTxt:setString(getLang("9461163"))
end

function TimeTreasureView:closeSelf(  )
	if self.m_inRequest then
		return
	end
	PopupViewController:call("removePopupView", self)
end

function TimeTreasureView:onExit()
  
end

function TimeTreasureView:onCleanup()
	self.m_mgrIns:getEnergyEvent():remove(self.onEnergyResp,self)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)

	self.m_data = nil
end

function TimeTreasureView:initView(data)
	self.m_data = data
	self.m_mgrIns = require("game.activity.TimeTreasure.TimeTreasureMgr").getInstance()
	self.m_mgrIns:getEnergyEvent():add(self.onEnergyResp,self)
	registerScriptObserver(self, self.refreshJuanNum, MSG_TOOL_CHANGE)
	local boxRootArr = {}

	self.m_requestAct = 101
	self.m_rewardAct = 102
	self.m_rewardAct2 = 103

	local gemArr = {}
	for i=1,6 do
		local tn = self.ui['m_box' .. i]
		table.insert(boxRootArr,tn)
		local gem = GemClass.new(i)
		tn:addChild(gem)

		gem:playShine("None")
		table.insert(gemArr,gem)
	end
	self.m_gemArr = gemArr

	self.m_boxRootArr = boxRootArr

	local box_ret = BoxClass.new(GemIndex.White,self.ui.m_boxNameTxt)
	self.ui.m_boxARoot:addChild(box_ret)
	self.m_boxInst = box_ret


	local staticTextArr = {
		{self.ui.m_pLabelTTF76,getLang("9461171",0)},
		{self.ui.m_pLabelTTF77,getLang("9461172")},
		{self.ui.m_juanDesc,getLang("9461173","")},
		{self.ui.m_fuqiDesc,getLang("113227",1)},
		{self.ui.m_fuqiTxt,getLang("111732")},
		{self.ui.m_previewTxt,getLang("660042")},
		{self.ui.m_junengTxt,getLang("9461191")},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

	local pClass = Drequire("utils.arrangeHorrizenCenter")
	self.m_adaptCenterCp = pClass.create(self.ui.m_adaptNode,6,640,2)
	self.m_adaptBtnCp = pClass.create(self.ui.m_btnTxt,6,270,2)


	local itemId = self.m_mgrIns:getTicketId()
	utils.resetItemIcon(self.ui.m_juanSpr,itemId)
	utils.resetItemIcon(self.ui.m_coinSpr2,itemId)

	local num_png_map = {
			["0"] = "ttr009_0.png",
			["1"] = "ttr008_1.png",
			["2"] = "ttr007_2.png",
			["3"] = "ttr006_3.png",
			["4"] = "ttr005_4.png",
			["5"] = "ttr004_5.png",
			["6"] = "ttr003_6.png",
			["7"] = "ttr002_7.png",
			["8"] = "ttr001_8.png",
			["9"] = "ttr000_9.png",
		}
	local bmClass = Drequire("utils.bmFontLabel")
	self.m_energyBmFont = bmClass.create("",num_png_map,{-22,50,1})
	self.ui.m_title1:addChild(self.m_energyBmFont)
	local px,py = self.ui.m_numbg:getPosition()
	self.m_energyBmFont:setPosition(cc.p(px,py))
	self.m_energyBmFont.m_oriX = px

	self.ui.m_enNum:setVisible(false)

	self:refreshStage(data.nowState,true)
	self:refreshEnergy(data.energyValue)
	self:refreshJuanNum()
	self:refreshButton(data)
	self:refreshCoinAndEneregyTxt(data)
	self:refreshResetTxt(data)

	self:adaptForPad(
	{
		{node=self.ui.m_top,offy=70},
		{node=self.ui.m_previewNode,offy=-45},
		{node=self.ui.m_title1,offy=-45},
		{node=self.ui.m_title2,offy=-15},
	}
    )

	self:adaptForXS({{node=self.ui.m_bottom,offy=Cocos_iPhoneXBottomSpace}})
	utils.attachBackFrom(self,"57445")
    return true
end

function TimeTreasureView:refreshJuanNum(  )
	local itemId = self.m_mgrIns:getTicketId()
	local _,tinfo = utils.getItemNameByItemId(itemId)
	local tn = tinfo and tinfo:call("getCNT") or 0
	self.ui.m_juantxt:setDimensions(0,20)
	self.ui.m_juantxt:setString(string.format("x%d",tn))
	self.m_adaptCenterCp:refreshLayout()
end

function TimeTreasureView:refreshStage( to_state,isInit )
	if self.m_preveState == to_state then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461182"))
		self.m_inRequest = nil
		return
	end

	self.m_preveState = to_state
	local gemIndex = (tonumber(to_state) or 0)
	self.m_preveGemIndex = gemIndex

	if isInit then
		for i,v in ipairs(self.m_gemArr) do
			local playState = i <= gemIndex
			v:playShine(playState and "idle" or "None")
		end

		self.m_boxInst:setGemIndex(gemIndex + 1)
	else
		for i,v in ipairs(self.m_gemArr) do
			if i < gemIndex then
				v:playShine("idle")
			elseif i == gemIndex then
				v:playShine("boom_idle")
			else
				v:playShine("None")
			end
			self.m_boxInst:setGemIndex(gemIndex)
			self:runAction(utils.getDelayAction(2.5,function (  )
				self.m_boxInst:setGemIndex(gemIndex + 1)
			end))
		end
	end
end

function TimeTreasureView:refreshEnergy( energyNumStr )
	local t_le = string.len(energyNumStr)
	local ts_map = self.m_ts_map
	if not ts_map then
		ts_map = {
			[1] = 1,
			[2] = 0.9,
			[3] = 0.7,
			[4] = 0.5,
			[5] = 0.4,
		}
		self.m_ts_map = ts_map
	end
	local ts = ts_map[t_le] or 0.2
	self.m_energyBmFont:setString(energyNumStr)
	self.m_energyBmFont:setScale(ts)
	local tw = self.m_energyBmFont.m_adaptCenterCp:getTotalWidth() * ts
	self.m_energyBmFont:setPositionX( self.m_energyBmFont.m_oriX - tw/2 )
end

function TimeTreasureView:onPreviewClick(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end
	self.m_mgrIns:showRewardPreView()
end

function TimeTreasureView:safeAct( actTag,dt,call_func )
	if self:getActionByTag(actTag) then
		self:stopActionByTag(actTag)
	end

	local tact = utils.getDelayAction(dt,call_func)
	tact:setTag(actTag)
	return tact
end

function TimeTreasureView:onEnergyClick(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end

	if self.m_inRequest then
		return
	end

	local _,mygold = utils.getItemNameByItemId(self.m_mgrIns:getTicketId())
    mygold = mygold and mygold:call("getCNT") or 0
    local coinNum = self.m_curPrice
    -- shootNum * self:getShootPrice(group)
    if mygold < coinNum  then
        self.m_mgrIns:showItemGetMethodView()
        return
    end

	self.m_inRequest = true
	local tact = self:safeAct(self.m_requestAct,15,function (  )
		self.m_inRequest = nil
	end)
	self:runAction(tact)

	self.m_mgrIns:requestEnergy()
end

function TimeTreasureView:onRestClick11(pSender, event)
	if utils.delayClickBtn(pSender,1) then
		return
	end

	if self.m_inRequest then
		return
	end

	if self:hasFreeEnergy() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9461190"))
	else
		YesNoDialog2(getLang("107527"), getLang("9461176"), function (  )
			self.m_mgrIns:requestReset()	
		end)
	end
end

function TimeTreasureView:onAddClick(pSender, event)
	if self.m_inRequest then
		return
	end
	self.m_mgrIns:showItemGetMethodView()
end

function TimeTreasureView:hasFreeEnergy(  )
	return self.m_data.nowState == '0'
end

function TimeTreasureView:numToPng( numStr )
	numStr = string.len(numStr) == 1 and numStr or '0'
	local num_png_map = self.m_num_png_map
	if not num_png_map then
		num_png_map = {
			["0"] = "ttr009_0.png",
			["1"] = "ttr008_1.png",
			["2"] = "ttr007_2.png",
			["3"] = "ttr006_3.png",
			["4"] = "ttr005_4.png",
			["5"] = "ttr004_5.png",
			["6"] = "ttr003_6.png",
			["7"] = "ttr002_7.png",
			["8"] = "ttr001_8.png",
			["9"] = "ttr000_9.png",
		}
		self.m_num_png_map = num_png_map
	end
	return num_png_map[numStr]
end

function TimeTreasureView:onEnergyResp( tbl, rewardArray )
	self.m_data = tbl
	self:refreshStage(tbl.nowState)

	local tFunc = function (  )
		self:refreshEnergy(tbl.energyValue)
		self:refreshJuanNum()
		self:refreshButton(tbl)
		self:refreshCoinAndEneregyTxt(tbl)
		self:refreshResetTxt(tbl)
	end
	

	if rewardArray then
		local tact = self:safeAct(self.m_rewardAct,1,function (  )
			createTableFlyReward(rewardArray)
		end)
		self:runAction(tact)

		local tact = self:safeAct(self.m_rewardAct2,2.5,function (  )
			tFunc()
			self.m_inRequest = nil
		end)
		self:runAction(tact)

	else
		tFunc()
	end
end

function TimeTreasureView:refreshButton( tbl )
	local can_recharge_en = (tonumber(tbl.nowState) or 0) < GemIndex.Golden
	self.ui.m_energyBtn:setEnabled(can_recharge_en)

	if not can_recharge_en then
		local guideComp = self:tryAttachGuideOnBuyBtn()
	    if guideComp then
	        guideComp:setShow(true)
	    end
	else
		local buyButton = self.ui.m_resetBtn
    	local guideComp = buyButton.m_guideComp
    	if guideComp then
    		guideComp:setShow(false)
    	end
	end
end

function TimeTreasureView:tryAttachGuideOnBuyBtn(  )
    local buyButton = self.ui.m_resetBtn
    local guideComp = buyButton.m_guideComp
    if not guideComp then
        guideComp = utils.getExtendClass("guideHand").create(2)
        buyButton:addChild(guideComp)
        buyButton.m_guideComp = guideComp
    end
    return guideComp
end

function TimeTreasureView:refreshCoinAndEneregyTxt( tbl )
	local prev_state = self.m_preveState
	if prev_state == '6' then
		prev_state = '5'
	end
	local findInfo = table.find(tbl.timeAndSpaceTreasureArray,function ( cur )
		return cur.treasureState == prev_state
	end)

	if findInfo then
		self.ui.m_pLabelTTF76:setString(getLang("9461171",findInfo.energyFull))
		self.ui.m_coinTxt:setString(findInfo.price)
		self.m_curPrice = tonumber(findInfo.price) or 0
		self.m_adaptBtnCp:refreshLayout()
	end
end

function TimeTreasureView:refreshResetTxt( tbl )
	self.ui.m_fuqiDesc:setString(getLang("113227",tbl.resetTime))
end

function TimeTreasureView:onClickBtnTip(pSender, event)
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461175")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return TimeTreasureView