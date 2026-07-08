local HeroManager = require("game.hero.HeroManager")
-------------------------------------------- HeroGarrisonEnterLabelCell Start --------------------------------------------
local HeroGarrisonEnterLabelCell = class("HeroGarrisonEnterLabelCell", function()
    return cc.Layer:create()
end)

function HeroGarrisonEnterLabelCell:create(idx)
    local ret = HeroGarrisonEnterLabelCell.new()
    Drequire("game.hero.NewHeroGarrison.HeroGarrisonEnterLabelCell_ui"):create(ret)
    return ret
end

function HeroGarrisonEnterLabelCell:refreshCell(info , idx)
	self.m_id = idx + 1
    self.m_data = info
    if self.m_data and self.m_data.m_effectShow and self.m_data.m_effectShow ~= "" and self.m_data.id and self.m_data.selecedHeroId and self.m_data.changedHeroId and self.m_data.selecedId then
		local effectName = ""
    	if self.m_data.effectDesc then
    		effectName = getLang(self.m_data.effectDesc)
    	end
    	local isUnlocked = false
		if self.m_data.unlockPersonNum and self.m_data.unlockPersonNum ~= "" and HeroManager:getOfficeOccupyNumByOfficeId(self.m_data.id) < tonumber(self.m_data.unlockPersonNum) and tonumber(self.m_data.unlockPersonNum) > 1 then
			-- 锁定为灰色
			self.ui.m_Marquee1:setColor(cc.c3b(125, 125, 125))
			self.ui.m_Label2:setColor(cc.c3b(125, 125, 125))
			self.ui.m_Label3:setColor(cc.c3b(125, 125, 125))
			effectName = effectName .. "(" .. getLang("169930" , self.m_data.unlockPersonNum) .. ")"
		else
			--未锁定 默认色
			isUnlocked = true
			self.ui.m_Marquee1:setColor(cc.c3b(158, 130, 100))
			self.ui.m_Label2:setColor(cc.c3b(158, 130, 100))
			self.ui.m_Label3:setColor(cc.c3b(86, 166, 40))
		end
		self.ui.m_Marquee1:setString(effectName)
		--heroOffice
		local heroEffect = self:getHeroOfficeBuff(self.m_data.id , self.m_data.m_effectShow)
		local heroEffectShow = self:getEffectSign(string.format("%.1f" , heroEffect), self.m_data.effectSign, self.m_data.effectPercent)
		--buiding
		local buildingEffect = HeroManager:getMyEffectValue(self.m_data.m_effectShow)
		if isUnlocked then
			buildingEffect = buildingEffect - heroEffect
		end
		local buildingEffectShow = self:getEffectSign(string.format("%.1f" ,buildingEffect), self.m_data.effectSign, self.m_data.effectPercent)
		if self.m_data.isShowOrigin and tonumber(self.m_data.isShowOrigin) == 1 then -- 主界面
			self.ui.m_Label3:setString(heroEffectShow)
			self.ui.m_Label2:setString(buildingEffectShow)
			if heroEffect==0 and isUnlocked then
				--数值无变化修改 棕色  其它情况默认绿色
				self.ui.m_Label3:setColor(cc.c3b(158, 130, 100))
			end
		else
			--changed heroOffice
			local changedHeroEffect = self:getHeroOfficeChangedBuff(self.m_data.selecedId , self.m_data.m_effectShow , self.m_data.selecedHeroId , self.m_data.changedHeroId)
			local changedHeroEffectSHow = string.format("%.1f" , changedHeroEffect)
			if changedHeroEffect >= 0 then
				changedHeroEffectSHow = "+"..changedHeroEffectSHow
				if changedHeroEffect == 0 and isUnlocked then
					--数值无变化修改 默认棕色
					self.ui.m_Label3:setColor(cc.c3b(158, 130, 100))
				end
			else
				--小于0是红色
				self.ui.m_Label3:setColor(cc.c3b(255, 0, 0))
			end
			if self.m_data.effectPercent and tonumber(self.m_data.effectPercent) == 1 then
				changedHeroEffectSHow = changedHeroEffectSHow.."%"
			end
			self.ui.m_Label2:setString(heroEffectShow)
			self.ui.m_Label3:setString(changedHeroEffectSHow)
		end
    end
end

function HeroGarrisonEnterLabelCell:getEffectSign(effectNum,  effectSign,effectPercent  )
	if effectSign then
		if effectNum == "-0.0" then
			effectNum = "0.0"
		end
		if tonumber(effectSign) == 1 then
			effectNum = "+" .. effectNum
		elseif tonumber(effectSign) == 2 then
			effectNum = "-" .. effectNum
		end
	end
	if effectPercent then
		if tonumber(effectPercent) == 1 then
			effectNum = effectNum .. "%"
		end
	end
	return effectNum
end

function HeroGarrisonEnterLabelCell:updateHeroEffectList(heroId, effectData) -- 1 2 3
	local effectNum=0
	if effectData then

		local heroEffectInfo = HeroManager.getHeroEffectInfo(tostring(heroId))
		if not heroEffectInfo or #heroEffectInfo <= 0 then
			return effectNum
		end
		local general_official_new = isFunOpenByKey('general_official_new')
		if general_official_new then
			local effectAddList = string.split(effectData, "+")
			local curTime = LuaController:call("getTimeStamp")
			for a,b in ipairs(effectAddList) do
				local effectMaxList = string.split(b, ";")
				local maxNum = 0
				for c,d in ipairs(effectMaxList) do
					local _num = 0
					for k,j in ipairs(heroEffectInfo) do
						local endT = tonumber(j.endTime)
						if endT > curTime then
						    if tonumber(d)==tonumber(j.effectId) then
						    	_num = _num+tonumber(j.effectNum);
						    end
						end
					end
					maxNum = math.max(maxNum, _num)
				end
				effectNum = effectNum + maxNum
			end
		else
			local effectList = string.split(effectData, ";")
			local curTime = LuaController:call("getTimeStamp")
			for i,v in ipairs(effectList) do
				for k,j in ipairs(heroEffectInfo) do
					local endT = tonumber(j.endTime)
					if endT > curTime then
					    if tonumber(v)==tonumber(j.effectId) then
					    	effectNum = effectNum + tonumber(j.effectNum)
					    end
					end
				end
			end
		end
	end
	return effectNum
end

function HeroGarrisonEnterLabelCell:getHeroOfficeBuff( officeId, effectData)
	local effectNum = 0
	for i=1,#self.m_data.heroOrderList do
    	if self.m_data.heroOrderList[i] and self.m_data.heroOrderList[i] ~= "" then
    		local multValue = 0.2
    		if HeroManager.heroOfficeMult[i] then
    			multValue = HeroManager.heroOfficeMult[i]
    		end
            effectNum = effectNum + self:updateHeroEffectList(self.m_data.heroOrderList[i] , effectData) * multValue
        end
    end
	return effectNum
end

function HeroGarrisonEnterLabelCell:getHeroOfficeChangedBuff(selecteId , effectData, selecedHeroId , changedHeroId  )
	local effectNum = 0
	local effectMulti = 1
	-- if selecteId and tonumber(selecteId) == 1 then
	-- 	effectMulti = HeroManager.heroOfficeMult1
	-- elseif selecteId and tonumber(selecteId) == 2 then
	-- 	effectMulti = HeroManager.heroOfficeMult2
	-- elseif selecteId and tonumber(selecteId) == 3 then
	-- 	effectMulti = HeroManager.heroOfficeMult3
	-- end
	local tmpIdx = tonumber(selecteId)
    if HeroManager.heroOfficeMult[tmpIdx] then
        effectMulti = HeroManager.heroOfficeMult[tmpIdx]
    end
	local selecteEffectNum = 0
	if selecedHeroId and selecedHeroId ~= "" then
		selecteEffectNum = self:updateHeroEffectList(selecedHeroId , effectData) * effectMulti
	end
	local changedEffectNum = 0
	if changedHeroId and changedHeroId ~= "" then
		changedEffectNum = self:updateHeroEffectList(changedHeroId , effectData) * effectMulti
	end
	effectNum = changedEffectNum - selecteEffectNum
	return effectNum
end
function HeroGarrisonEnterLabelCell:onEnter()
end

function HeroGarrisonEnterLabelCell:onExit()
end


-------------------------------------------- HeroGarrisonEnterLabelCell End --------------------------------------------

return HeroGarrisonEnterLabelCell