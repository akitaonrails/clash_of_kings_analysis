
local NewCivilizationPopupCell = class("NewCivilizationPopupCell", function()
    return cc.Layer:create()
end)

function NewCivilizationPopupCell:create(idx)
    local ret = NewCivilizationPopupCell.new()
    Drequire("game.civilization.prestige.NewCivilizationPopupCell_ui"):create(ret)
    return ret
end

function NewCivilizationPopupCell:initView(idx )
    return true
end

function NewCivilizationPopupCell:refreshCell(info , idx)
	dump(info, "546678")
	self.m_info = info
	self.m_idx = idx
	if self.m_info.civilization_type and self.m_info.civilization_prestige then
		local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("CivilizationRace_" .. self.m_info.civilization_type..".png")
		if ret then
			self.ui.m_civiSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "CivilizationRace_" .. self.m_info.civilization_type..".png"))
		end
		self.ui.m_civiLabel:setString(CivilizationController:getCivilizationNameByType(self.m_info.civilization_type))

        local level = CivilizationController:getReputaTionLevelByPoint(tonumber(self.m_info.civilization_prestige))
		local data = CivilizationController:getReputationLevelDatabyPoint(tonumber(self.m_info.civilization_prestige))
        if data then 
        	if data.value then
                --self.ui.m_desLabel:setString(getLang(data.dialog) .. getLang(data.value))
                local str =string.join("",getLang(data.dialog),getLang(data.value)," (lv.",tostring(level),")")
                self.ui.m_desLabel:setString(str)
            else
                --self.ui.m_desLabel:setString(getLang(data.dialog))
                local str =string.join("",getLang(data.dialog)," (lv.",tostring(level),")")
                self.ui.m_desLabel:setString(str)
            end
            local levelCount =tonumber(level)
            --等级颜色调整
            if levelCount>=0 and levelCount<=5 then   --白         
                self.ui.m_desLabel:setColor(cc.c3b(255, 255, 255))
            elseif levelCount>=6 and levelCount<=11 then  --绿
                self.ui.m_desLabel:setColor(cc.c3b(132, 233, 170))
            elseif levelCount>=12 and levelCount<=17 then   --蓝
                self.ui.m_desLabel:setColor(cc.c3b(61, 164, 198))
            elseif levelCount>=18 and levelCount<=23 then   --紫
                self.ui.m_desLabel:setColor(cc.c3b(156, 100, 174))
            elseif levelCount>=24 and levelCount<=29 then   --橙
                self.ui.m_desLabel:setColor(cc.c3b(208, 124, 68))
            elseif levelCount == 30 then    --金
                self.ui.m_desLabel:setColor(cc.c3b(255, 226, 65))
            end
            
            if data.icon then
                local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
                if (ret) then
                    self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon..".png"))
                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 64, true)
                end
            end
        end
	end
end

function NewCivilizationPopupCell:onEnter()
end

function NewCivilizationPopupCell:onExit()
end


return NewCivilizationPopupCell