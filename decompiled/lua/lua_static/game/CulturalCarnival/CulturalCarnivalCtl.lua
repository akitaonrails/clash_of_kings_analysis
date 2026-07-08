-- cok 文化狂欢节 控制类    -- 仿照 七周年
local table = table

local CulturalCarnivalCtl = class("CulturalCarnivalCtl")
local _CulturalCarnivalInstance = nil

-- 活动相关配置
local _GROUP_KEY = "cultural_carnival_activity" -- 前端活动表字段
local _ACT_ID = "57633"
local _ACT_FUNCTION_KEY = "cok_cultural_carnival"


function CulturalCarnivalCtl.getInstance()
    if not _CulturalCarnivalInstance then
        _CulturalCarnivalInstance = CulturalCarnivalCtl.new()
    end
    return _CulturalCarnivalInstance
end

function CulturalCarnivalCtl:ctor()
   self.actDataXml = CCCommonUtilsForLua:getGroupByKey(_GROUP_KEY)
end

function CulturalCarnivalCtl:getActId()
    return _ACT_ID
end

----主UI ICON----
function CulturalCarnivalCtl:checkIcon()
    if self:isOpen() then
        self:tryCreateIcon()      
   end
end

function CulturalCarnivalCtl:isOpen( ... )
    if isCrossServerNow() then return end
    local actObj = ActivityController:call("getActObj", _ACT_ID) 
    if actObj then
        self.actObj = actObj
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then            
           return true
        end
    end
    return false
end

function CulturalCarnivalCtl:getActObj()
    return ActivityController:call("getActObj", _ACT_ID)     
end

-- 获取 开着的 活动
function CulturalCarnivalCtl:getUnLockActLst()
    local data = {}
	local now = getWorldTime()
    for k,v in pairs(self.actDataXml or {}) do
        if nil == v.show or "1" == v.show then
			if string.isNilOrEmpty(v.actId) then
                table.insert(data, v)
			else
				local actObj = ActivityController:call("getActObj", v.actId) 
				if actObj then
					local startTime = actObj:getProperty("startTime")
					local endTime = actObj:getProperty("endTime")
					if startTime < now and (now < endTime or endTime == 0) then
						table.insert(data, v)
					end
				end
			end
        end
    end

    table.sort(data, function(a, b)
        return atoi(a.order) < atoi(b.order)
    end)

    return data
end

---- 主UI ICON begin ----
function CulturalCarnivalCtl:getIconConfig()
   return { iconName = "game.CulturalCarnival.CulturalCarnivalIcon", iconType = 6, order = 2 }
end

function CulturalCarnivalCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function CulturalCarnivalCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function CulturalCarnivalCtl:showPopView()
    --活动未开始
    if not self:isOpen() then        
        return 
    end 

    local view = Drequire("game.CulturalCarnival.CulturalCarnivalActPage"):create()
    PopupViewController:addPopupInView(view)
end

---- 主UI ICON end ----

function CulturalCarnivalCtl:purge()
    _CulturalCarnivalInstance = nil
end

return CulturalCarnivalCtl
