local ShadowDragonRankController = class("ShadowDragonRankController", Drequire("game.CommonPopup.commonRank.CommonRankController"))

-- boss排行
local ShadowDragonRankCmd = class("ShadowDragonRankCmd",LuaCommandBase)
function ShadowDragonRankCmd.req(params, callBack)
    local ret = ShadowDragonRankCmd.new()    
    ret:initWithName("worldboss")
    ret:putParam("op", CCInteger:create(1))
    ret:putParam("type", CCInteger:create(params.type))
    ret:putParam("page", CCInteger:create(params.page))
    ret.callBack = callBack
    ret:send()
end

function ShadowDragonRankCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "ShadowDragonRankCmd:handleReceive+++ ")
    if self.callBack then self.callBack(tbl) end
    return true
end 

function ShadowDragonRankController:reqData(params)
    local function callBack(data)
        self:processRankData(data, params)
    end
    ShadowDragonRankCmd.req(params, callBack)
end

return ShadowDragonRankController 