local MagicIndexCell = class("MagicIndexCell", function()
    return cc.Layer:create()
end)

function MagicIndexCell:create(idx)
    local ret = MagicIndexCell.new()
    Drequire("game.magic.index.MagicIndexCell_ui"):create(ret)
    return ret
end

function MagicIndexCell:refreshCell(info , idx)
	-- dump(info, "MagicIndexCell:refreshCell~~")
	self.m_info = info
	self.m_id = info.id 
	self.m_idx = idx
	self.m_isTouchedMore = false
	self.m_skillTbl = {}
	self.m_propTbl = {}
	self.ui.m_propertyNode:setVisible(false)
	self:setData()

	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

    self:registerScriptTouchHandler(onTouch)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function MagicIndexCell:setData(  )
	local name = CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "name")
	self.ui.m_titleTxt:setString(getLang(name))

	local skillIdStr = CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "skill_id")
	self.m_skillTbl = string.split(skillIdStr, "|")
	local skillTbl = {}
	for i=1, #self.m_skillTbl do
		local obj = {}
		obj.skillId = self.m_skillTbl[i]
		obj.allCount = #self.m_skillTbl
		skillTbl[#skillTbl+1] = obj
	end
	self.ui:setTableViewDataSource("m_skillList",skillTbl)
	self.ui.m_skillList:setTouchEnabled(false)
	local curStarLv = -1
    local needSkillVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", tostring(self.m_id), "skill_id"), "|")
    -- dump(needSkillVec,"MagicIndexCell:setData 2222")
    --获得所有所需技能的最低星级
    for k,v in pairs(needSkillVec) do 
        if MagicManager.m_skillTbl[v].isActived == true then 
            if curStarLv >= 0 then 
                curStarLv = math.min(curStarLv, tonumber(MagicManager.m_skillTbl[v].star))
            else 
                curStarLv = tonumber(MagicManager.m_skillTbl[v].star)
            end
        else
        	curStarLv = 0
        end
    end
    -- MyPrint("MagicIndexCell:setData~~",curStarLv)
	local needStarVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "star"), "|")
    local descVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "desc"), "|")
    local numVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "value"), "|")
    local typeVec = string.split(CCCommonUtilsForLua:getPropByIdGroup("magic_atlas", self.m_id, "type"), "|")
    for i=1, #needStarVec do
    	local listObj = {}
    	listObj.desc = descVec[i]
    	listObj.num = numVec[i]
    	listObj.type = typeVec[i]
    	listObj.star = needStarVec[i]
    	if tonumber(needStarVec[i]) <= curStarLv then 
   			listObj.isActived = "1"
    		self.m_propTbl[#self.m_propTbl+1] = listObj
    	else
    		listObj.isActived = "0"
    		self.m_propTbl[#self.m_propTbl+1] = listObj
    	end
    end
    -- dump(self.m_propTbl,"MagicIndexCell:setData self.m_propTbl")

    self.ui.m_propBg:setContentSize(cc.size(600,math.max(100, #self.m_propTbl*25)+35))
    self.ui.m_propList:setViewSize(cc.size(600,math.max(100, #self.m_propTbl*25)))
    self.ui.m_propLabel:setPositionY(math.max(110,#self.m_propTbl*25+35))
    self.ui:setTableViewDataSource("m_propList",self.m_propTbl)
    self.ui.m_propList:setTouchEnabled(false)
    self:setTouchedStatus()
end

function MagicIndexCell:setTouchedStatus(  )
	if self.m_info.touchedIndex ~= nil then
		if self.m_info.touchedIndex == self.m_idx then 
			self.ui.m_arrowSpr:setRotation(-90)
			self.ui.m_propertyNode:setVisible(true)
			self.ui.m_upNode:setPositionY(math.max(110,#self.m_propTbl*25+45))
			self.m_isTouchedMore = true
		else
			self.ui.m_arrowSpr:setRotation(90)
			self.ui.m_propertyNode:setVisible(false)
			self.ui.m_upNode:setPositionY(0)
			self.m_isTouchedMore = false
		end
	end
end

function MagicIndexCell:cellSizeForTable(tab, idx)
	if tab == self.ui.m_skillList then 
		local width = 300
		if #self.m_skillTbl ~= 0 then 
			width = 600 / (#self.m_skillTbl)
		end
		return width, 138
	elseif tab == self.ui.m_propList then
		return 600,25
	end 
end

function MagicIndexCell:onTouchBegan( x,y )
	if isTouchInside(self.ui.m_arrowSpr ,x,y) then 
		if self.m_isTouchedMore == false then 
			local pobj = CCDictionary:create()
	        pobj:setObject(CCInteger:create(self.m_idx), "touchedCellIndex")
	        pobj:setObject(CCInteger:create(#self.m_propTbl), "propCount")
	        CCSafeNotificationCenter:postNotification("MagicIndex_Cell_Touched",pobj)
		else
			local pobj = CCDictionary:create()
	        pobj:setObject(CCInteger:create(-1), "touchedCellIndex")
	        pobj:setObject(CCInteger:create(#self.m_propTbl), "propCount")
	        CCSafeNotificationCenter:postNotification("MagicIndex_Cell_Touched",pobj)
		end

	end
	return true
end

function MagicIndexCell:onTouchMoved( x,y )
	
end

function MagicIndexCell:onTouchEnded( x,y )
	
end

function MagicIndexCell:onEnter(  )

end

function MagicIndexCell:onExit( )

end



return MagicIndexCell
