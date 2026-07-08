local AllianceDuelSoldierInfoCell = class("AllianceDuelSoldierInfoCell", cc.TableViewCell)

function AllianceDuelSoldierInfoCell:create()
    local cell = AllianceDuelSoldierInfoCell.new()
    Drequire("game.AllianceDuel.AllianceDuelSoldierInfoCell_ui"):create(cell, 0)
    return cell
end

function AllianceDuelSoldierInfoCell:refreshCell(info, idx)
    self.info = info
	self.idx = idx
	
	for i=1, 2 do
		self.ui["m_node" .. i]:setVisible(true)
        local data = self.info[i]
        if data then
            self:setData(data, i)
        else
            self.ui["m_node" .. i]:setVisible(false)
        end
    end
end

function AllianceDuelSoldierInfoCell:setData(data, nodeIndex)
	if data.itemId == "" then
		return
	end
	self.ui["m_levelNode" .. nodeIndex]:removeAllChildren()
	if data.itemType == 1 then 
		-- 英雄
		-- title
		-- data.itemId = "53515"
		local title = _lang(CCCommonUtilsForLua:call("getPropById", data.itemId, "title"))
		self.ui["m_nameTxt" .. nodeIndex]:setString(title)

		-- name
		local name = _lang(CCCommonUtilsForLua:call("getPropById", data.itemId, "name"))
		self.ui["m_numTxt" .. nodeIndex]:setString(name)

		-- level
		if data.itemNum then
			local lvStr = "Lv." .. data.itemNum
			local levelLabel = CCLabelIF:call("create")
			levelLabel:call("setString",lvStr)
			levelLabel:call("setFontSize", 18)
			levelLabel:setColor(cc.c3b(178,162,139))
			-- self.m_levelNode:removeAllChildren()
			self.ui["m_levelNode" .. nodeIndex]:addChild(levelLabel)
		end
		
		-- icon
		local pic = CCCommonUtilsForLua:call("getPropById", data.itemId, "pic")
		pic = pic .. ".png"
		local cf = CCLoadSprite:call("getSF", pic)
		if cf == nil then 
			pic = "hero_head_1.png"
		end
		local spr = CCLoadSprite:call("createSprite", pic)
		-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90)
		spr:setScale(0.85)
		self.ui["m_iconNode" .. nodeIndex]:removeAllChildren()
		self.ui["m_iconNode" .. nodeIndex]:addChild(spr)

	elseif data.itemType == 2 then -- 龙信息
		-- name
		local name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", data.itemId, "name")
		self.ui["m_nameTxt" .. nodeIndex]:setString(getLang(name))

		self.ui["m_numTxt" .. nodeIndex]:setString("")

		-- level
		if data.itemNum then
			local lvStr = "Lv." .. data.itemNum
			local levelLabel = CCLabelIF:call("create")
			levelLabel:call("setString",lvStr)
			levelLabel:call("setFontSize", 18)
			levelLabel:setColor(cc.c3b(178,162,139))
			-- self.ui["m_levelNode" .. index]:removeAllChildren()
			self.ui["m_levelNode" .. nodeIndex]:addChild(levelLabel)
		end
		
		-- icon
		local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", data.itemId, "head_icon")
		pic = pic .. ".png"
		local cf = CCLoadSprite:call("getSF", pic)
		if cf == nil then 
			pic = "hero_head_1.png"
		end
		local spr = CCLoadSprite:call("createSprite", pic)
		-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90)
		spr:setScale(0.85)
		self.ui["m_iconNode" .. nodeIndex]:removeAllChildren()
		self.ui["m_iconNode" .. nodeIndex]:addChild(spr)
	else
		-- 兵种
		-- name 
		local name = CCCommonUtilsForLua:call("getNameById", data.itemId)
		self.ui["m_nameTxt" .. nodeIndex]:setString(name)
		
		self.ui["m_numTxt" .. nodeIndex]:setString(data.itemNum)
		local index = tonumber(data.itemId)/100 - 1070 + 200
        local icon = ArmyController:call("getArmyIconById", data.itemId)
        
		CCLoadSprite:call("doResourceByCommonIndex", index, true)

		local pic = SoldierIconCell:call("create", icon, 130,data.itemId,true,0)
		self.ui["m_iconNode" .. nodeIndex]:addChild(pic)
		
		self.ui["m_levelNode" .. nodeIndex]:removeAllChildren()
		local num1 = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", data.itemId, "level")
		local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))
		self.ui["m_levelNode" .. nodeIndex]:addChild(pic1)

	end
end

function AllianceDuelSoldierInfoCell:onEnter()
	
end

function AllianceDuelSoldierInfoCell:onExit()
	
end



return AllianceDuelSoldierInfoCell