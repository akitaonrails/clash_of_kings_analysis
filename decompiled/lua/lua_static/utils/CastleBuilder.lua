-- 通用 城堡创建
local CastleBuilder = class("CastleBuilder", cc.Node)
local OFFSET_X = 0
local OFFSET_Y = -150
local DEFAULT_OFFSET_X = 0
---------------------------------------------------------------------------------------------
-- create -- 创建函数
---------------------------------------------------------------------------------------------
function CastleBuilder:create( params )
    local view = CastleBuilder.new()
	if view:init(params) then 
		return view
	end
	return false
end
---------------------------------------------------------------------------------------------
-- init -- 初始化数据
---------------------------------------------------------------------------------------------
function CastleBuilder:init(params)
    local status_id = params and atoi(params.id) or 0
    if status_id == 0 then
        status_id = AvatarController:call("getActiveStatusByType", AvatarType_Castle)
    end
    local actStatusWings = AvatarController:call("getActiveStatusByType", AvatarType_Wings)
    if actStatusWings > 0 then
        local groupCityStatusId = AvatarController:getInstance():call("getGroupCityStatus", status_id, actStatusWings)
        if groupCityStatusId > 0 then
            status_id = groupCityStatusId
        end
    end
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", status_id)
    if ainfo then 
        local skinName = ainfo:call("getOutCastleConfigName")
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
        avatarShow:setPosition(ccp(OFFSET_X, OFFSET_Y))
        self:addChild(avatarShow)
    else
        local defCastle = 'face_defCastle_out'
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView"):create(defCastle)
        avatarShow:setPosition(ccp(OFFSET_X + DEFAULT_OFFSET_X, OFFSET_Y))
        self:addChild(avatarShow)
    end
    return true
end
return CastleBuilder