

local BattleSkillGroup = class("BattleSkillGroup")

function BattleSkillGroup:ctor(ui)
    self.ui = ui
    self.isSort = false 
end

function BattleSkillGroup:setSkills(skillList)
    if self.skills == nil then 
    	self.skills = {}
		self.isSort = true 
	end
	local index = 0
	--self.ui.m_skillNode:removeAllChildren()
    
	if self.isSort then 
		self.isSort  =  false 
		table.sort(skillList,function(a,b)
           
			return tonumber(a.configId) < tonumber(b.configId)
		end)

		
	end 
	
	
	for _, v in ipairs(skillList) do
	
		if v.isContinued ~= "1" then 
			if self.skills[v.configId] == nil then 
				self.skills[v.configId] = Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidSkillIcon"):create(v.configId)
				self.skills[v.configId]:setPositionX(20)
				self.skills[v.configId]:setPositionY(index*-120)
				self.ui.m_skillNode:addChild( self.skills[v.configId] )
			end
			self.skills[v.configId]:updateTime(tonumber(v.cdEndTime))
			index = index + 1
		end
	end
end

function BattleSkillGroup:cleanSkillNode() --转换阶段时先清除node
	
	if self.skills then 
		 for k,v in pairs(self.skills) do  
			v:stopAllActions()
		 end 
	   
		 self.skills = {}
	end 
	
	self.ui.m_skillNode:removeAllChildren()
	self.isSort = true 
end 

function BattleSkillGroup:updateIconCD(data)

	-- dump("收到技能推送")
	-- dump(data.skillId)
	-- dump( self.skills[data.skillId])
	if self.skills~=nil and self.skills[data.skillId] ~= nil then 
		self.skills[data.skillId]:updateTime(tonumber(data.cdEndTime))
	end
end

return BattleSkillGroup