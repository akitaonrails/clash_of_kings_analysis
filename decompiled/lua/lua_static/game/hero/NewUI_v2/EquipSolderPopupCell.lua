local EquipSolderPopupCell = class("EquipSolderPopupCell", function()
	return cc.Layer:create()
end)

function EquipSolderPopupCell:create()
	local view = EquipSolderPopupCell.new()
	Drequire("game.hero.NewUI_v2.EquipSolderPopupCell_ui"):create(view)
	return view
end

function EquipSolderPopupCell:refreshCell(info , idx)
	self.ui.m_resonanceNode:setVisible(false)
	self.ui.m_iconNode:removeAllChildren()
	local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "suit", tostring(info.suitId), "icon") .. ".png"
	local spr = CCLoadSprite:call("createSprite", icon, CCLoadSpriteType.CCLoadSpriteType_EQUIP)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 100, true)
	self.ui.m_iconNode:addChild(spr)
	self.heroId = info.heroId
	self.count = info.equipNum
	self.parent = info.parent

	local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "suit", tostring(info.suitId), "suit_color"))
	local lblColor = cc.c3b(199, 190, 179)
	if color == 1 then
		lblColor = cc.c3b(86, 229, 120)
	elseif color == 2 then
		lblColor = cc.c3b(69, 153, 248)
	elseif color == 3 then
		lblColor = cc.c3b(175, 73, 234)
	elseif color == 4 then
		lblColor = cc.c3b(232, 119, 31)
	elseif color == 5 then
		lblColor = cc.c3b(237, 213, 56)
	end

	local name = CCCommonUtilsForLua:call("getPropByIdGroup", "suit", tostring(info.suitId), "group_name")
	self.ui.m_nameLabel:setString(getLang(name))
	self.ui.m_nameLabel:setColor(lblColor)

	local sinfo = EquipmentController:call("getSuitInfoById", info.suitId)
	if sinfo then
		for i = 1, 3 do
			local infoLable = self.ui['m_infoLabel'..i]
			local infoSpr = self.ui['m_infoSpr'..i]
			local suitIcon = sinfo:call('getSuitIcon')
			infoSpr:setSpriteFrame(CCLoadSprite:loadResource(suitIcon..'.png'))
			local needCnt = i * 2
			local dinfo = sinfo:call("getSuitBuffInfoByNeedCnt", needCnt)
			if dinfo then
				infoLable:setString(getLang("190002") .. "(" .. needCnt .. "): " .. getLang(dinfo:call("getShowDia")) .. dinfo:call("getBuffStr"))
				if info.equipNum >= needCnt then
					infoLable:setColor(lblColor)
				else
					infoLable:setColor(cc.c3b(126, 116, 104))
				end
			end
			local space = 5
			infoSpr:setPositionX(infoLable:getPositionX()-infoLable:getContentSize().width/2-infoSpr:getBoundingBox().width/2-space)
		end
	end

	local effNum = EquipmentController:call("getResonanceEffNumForLua",info.equipNum)
	-- 每一个英雄只能满足一套装备强化
	if self.parent.setSize and info.suitId == self.parent.resonanceSuitId then
		self:setResonanceInfo(info.suitId,effNum)
	end
end
function EquipSolderPopupCell:setResonanceInfo(suitId,effNum)
	self.ui.m_title2:setString(getLang("221221"))
	self.ui.m_title3:setString("("..getLang("221223",self.count,effNum)..")")
	self.ui.m_title3:setPositionX(self.ui.m_title2:getPositionX()+self.ui.m_title2:getContentSize().width/2+5)
	local strengthLv = 999
	for i = 0, 5 do
		local equipUuid = EquipmentController:call("FindOnEquipBySite", i, self.heroId)
		if equipUuid ~= "" then
			local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", equipUuid)
			if equipInfo then
				local strLv =  equipInfo:call("getStrengthLevel") or 0		
				if strengthLv > strLv then
					strengthLv = strLv
				end
			end
		end
	end

	-- if strengthLv == 0 then
	-- 	return
	-- end

	local function createDialog(dialog,pos,color)
		if dialog == "" then return nil end
		color = color or cc.c3b(222,222,222)
		local label = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
		-- label:setString(getLang(dialog).." +"..value)
		label:setString(dialog)
		local _wid = label:getContentSize().width
		pos.x = 0
		label:setColor(color)
		label:setPosition(pos)
		label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
		label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
		label:setAnchorPoint(ccp(0.5, 0.5))
		return label
	end


	local sinfo = EquipmentController:call("getSuitInfoById", suitId)
	if sinfo and sinfo:call("getBeResonance") then
		self.ui.m_rootNode:setPositionY(240)
		local strengDescId = "221222"
		self.ui.m_resonanceNode:setVisible(true)
		self.ui.m_labelNode:removeAllChildren()
		local strengthLvs = sinfo:call("getAllStrengthStagesForLua")
		local lvls = string.isNilOrEmpty(strengthLv) and {2,4,6,8,10} or string.split(strengthLvs,":")

		for txt_cnt,j in ipairs(lvls) do
			local i = tonumber(j)
			local rinfo = sinfo:call("getSuitResonanceInfoByLevel", i)
			if rinfo then
				local enableResonance = strengthLv >= i				
				local function parseStr(str,res,type)
					local tempTbl = string.split(str,"|")
					for k, v in ipairs(tempTbl or {}) do
						if v ~= "" then
							local info = string.split(v,";")
							local key=info[1]
							if #info==2 and info[2] ~= "0" then	
								local str_value	
								local valueType = "0" --0数值 1百分比								
								if string.find(info[2],":") then
									valueType = string.sub( info[2],string.len(info[2]),string.len(info[2]))								
									info[2] = string.sub( info[2],1,string.len(info[2])-2)
								end
								if type == 1 then
									str_value = tonumber(info[2])*effNum/100									
								end

								if not res.key then
									local cell = {dia=info[2],valueType=valueType,value=""}									
									res.key = cell
								else									
									res.key.value = str_value
								end

							end
						end
					end
				end
				local effValueStr = rinfo:call("getAllEffectNumsForLua")							
				local effBuffStr = rinfo:call("getAllBuffStrForLua")				
				local str_tbl = {}

				parseStr(effBuffStr,str_tbl,0)
				parseStr(effValueStr,str_tbl,1)

				local pos_x = -220
				local pos_y = 0
				local dis_y = 30

				local dialogs = {}
				for k,v in pairs(str_tbl or {}) do
					local _type = v.valueType == "1" and "%%" or ""
					local dialog = string.format( "%s+%s".._type,getLang(v.dia),v.value)
					table.insert(dialogs,dialog)
				end
				local strContent = string.format("%s %s",getLang(strengDescId,i),table.concat(dialogs,''))
				local label = createDialog(strContent,cc.p(pos_x,pos_y - (txt_cnt - 1)*dis_y),
					EquipmentController:getSuitColor(suitId,not enableResonance))
				if label then
					self.ui.m_labelNode:addChild(label)
					self.ui.m_lineSpr:setPositionY(label:getPositionY()-80)
				end
			end
		end	
	end
	
end
return EquipSolderPopupCell
