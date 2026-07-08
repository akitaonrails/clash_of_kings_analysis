local AnniversaryCelebrationSignedCell = class("AnniversaryCelebrationSignedCell",
    function()
        return cc.Layer:create()
    end
)
AnniversaryCelebrationSignedCell.__index = AnniversaryCelebrationSignedCell

function AnniversaryCelebrationSignedCell:create(idx)
    local ret = AnniversaryCelebrationSignedCell.new()
    Drequire("game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedCell_ui"):create(ret)
    return ret
end

function AnniversaryCelebrationSignedCell:refreshCell(info , idx)
	-- dump(info,"AnniversaryCelebrationSignedCell:refreshCell+++", 10)
	if not info then 
		return
	end

	self.m_info = info

	for k=1,5 do 
		local picNode = self.ui["m_pic"..k]
		local numLabel = self.ui["m_labelPoint"..k]
		local dayLable = self.ui["m_dayLabel"..k]
		local checkSpr = self.ui["m_spCheck"..k]
		local checkSprx = self.ui["m_spCheckx"..k]
		local spBg = self.ui["m_spBg"..k]
		local particalToday = self.ui["m_particleNode"..k]
        local hotParticle = self.ui["m_hotParticle"..k]
		if info[k] and picNode and numLabel and dayLable and checkSpr and checkSprx and spBg and particalToday and hotParticle then
			picNode:removeAllChildren() 
			picNode:setVisible(true) 
			local itemType = 0
			if info[k].raw_reward[1].type == "37" then -- 龙技能
				itemType = 2
			end
			local itemData = { type = itemType, itemId = info[k].raw_reward[1].value.id, num=tonumber(info[k].raw_reward[1].value.num) }
			LibaoCommonFunc.createItemInfoShow(itemData, picNode, 75, nil, numLabel, nil, true)

    		dayLable:setString(_lang_1("9441872", info[k].raw_day))	--9441872=第{0}天
   --  		local function setSprGray(node, bGray)
			-- 	local childTable = node:getChildren()
			-- 	if childTable and #childTable > 0 then 
			-- 		for i = 1,#childTable do
			-- 			if tolua.type(childTable[i]) == "cc.Sprite" then
			-- 				CCCommonUtilsForLua:call("setSpriteGray", childTable[i], bGray)
			-- 			end
			-- 		end
			-- 	end
			-- end
			if info[k].m_reverseFlag then
				if not info[k].receive then
					self:setSprGray(picNode,not info[k].passed)
				end
			else
				self:setSprGray(picNode,info[k].passed)
			end
			if info[k].isToday and info[k].receive == true then
				self:setSprGray(picNode, true)
			end
			particalToday:setVisible(info[k].isToday)
			
			if info[k].receive == false then 
				checkSpr:setVisible(false)
				checkSprx:setVisible(info[k].passed)
			else
				checkSpr:setVisible(true)
				checkSprx:setVisible(false)
			end

			if info[k].m_reverseFlag and info[k].passed then
				checkSprx:setVisible(false)
			end

			hotParticle:removeAllChildren()
			if info[k].passed == false and info[k].flash == "1" then 
				for j=0,2 do
					local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
					particle:setScale(1.05)
					hotParticle:addChild(particle, -1)
				end
			end
			CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spBg, true)
    	else
    		if picNode then 
    			picNode:setVisible(false)
    		end
    	end
    end
end

function AnniversaryCelebrationSignedCell:setSprGray( node, bGray )
	local childTable = node:getChildren()
	if childTable and #childTable > 0 then 
		for i = 1,#childTable do
			if tolua.type(childTable[i]) == "cc.Sprite" then
				CCCommonUtilsForLua:call("setSpriteGray", childTable[i], bGray)
			end
		end
	end
end

function AnniversaryCelebrationSignedCell:reverseGray( isRe )
	local info = self.m_info
	for k=1,5 do 
		local picNode = self.ui["m_pic"..k]
		local tn = self.ui['m_node'..k]
		local spr_x = self.ui["m_spCheckx"..k]
		local node_btn = tn.m_nodeBtn

		if isRe then
			if not info[k].receive then
				self:setSprGray(picNode,not info[k].passed)
			
				if not node_btn then
					-- node_btn = 
					node_btn = self:makeBtn()
					tn:addChild(node_btn)
					tn.m_nodeBtn = node_btn
					node_btn.m_ud = k
				end

				node_btn:setVisible(info[k].passed)
			end
			if info[k].passed then
				spr_x:setVisible(false)
			end
		else
			self:setSprGray(picNode,info[k].passed)

			if node_btn then
				node_btn:setVisible(false)
			end

			spr_x:setVisible(info[k].passed and not info[k].receive)
		end
	end
end

function AnniversaryCelebrationSignedCell:makeBtn(  )
	local btn = cc.ControlButton:create("", "Helvetica", 22)
	-- kuang4.png
	-- blankFrame.png
	-- CCCommonUtilsForLua:call("setButtonSprite", btn, "kuang4.png")
	CCCommonUtilsForLua:call("setButtonSprite", btn, "blankFrame.png")
	local iconSize = cc.size(110,110)
	btn:setPreferredSize(iconSize)
	-- btn:setPosition(cc.p(iconSize.width/2,-iconSize.height/2))
	btn:addHandleOfControlEvent(handler(self,self.onClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	btn:addHandleOfControlEvent(function ( pSender,event_type )
		pSender.m_hadTouched = false
	end, cc.CONTROL_EVENTTYPE_DRAG_OUTSIDE)

	btn:addHandleOfControlEvent(function ( pSender,event_type )
		pSender.m_hadTouched = true
	end, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
	btn:setSwallowsTouches(false)
	return btn
end

function AnniversaryCelebrationSignedCell:onClick( pSender )
	-- cclog("AnniversaryCelebrationSignedCell:onClick(  )")
	-- utils.dump(self.m_info,"AnniversaryCelebrationSignedCell:onClick(  )")
	local mgr_ins = require("game.WelfareIntegrate.AnniversaryCelebrationSigned.FestivalSigned.FestivalSignedController").getInstance()
	mgr_ins:handleClickLostBtn(self.m_info,pSender.m_ud)
	mgr_ins:getClickLostEvent():emit(self.m_info,pSender.m_ud)
end

function AnniversaryCelebrationSignedCell:onEnter()

end

function AnniversaryCelebrationSignedCell:onExit()

end


return AnniversaryCelebrationSignedCell