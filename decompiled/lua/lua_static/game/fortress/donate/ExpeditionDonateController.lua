-- 远征捐献控制类
local ExpeditionDonateController = class("ExpeditionDonateController")
local _ExpeditionDonateController_ = _ExpeditionDonateController_ or nil

function ExpeditionDonateController.getInstance()
    if not _ExpeditionDonateController_ then
        _ExpeditionDonateController_ = ExpeditionDonateController.new()
    end
    return _ExpeditionDonateController_
end

function ExpeditionDonateController:ctor()
    self.donateItemConfig = {}
    self.sumScore = 0
    self.level = 0
    self.donationScore = 0
    self:getDonateBuffConfig()
end

function ExpeditionDonateController:purge()
    self.donateBuffConfig = nil
    self.donateItemConfig = nil
    self.sumScore = nil
    self.level = nil
    self.donationScore = nil
end

function ExpeditionDonateController:reqInfo()
    utils.requestServer( 'newExpedition.donationInfo', nil, nil, function ( tbl )
            -- dump(tbl,"newExpedition.donationInfo------")
            self:refreshMainView(tbl)
    end ,nil)
end

function ExpeditionDonateController:reqDonate(donateItem)
    local reqPara = {{"donation", CCString:create(donateItem)}}
    utils.requestServer( 'newExpedition.donationItem', reqPara, nil, function ( tbl )
            -- dump(tbl,"newExpedition.donationItem------")
            self:refreshMainView(tbl)
            --提示捐献成功
            LuaController:flyHint("", "", getLang("164116")) 
            
    end ,nil)
end

function ExpeditionDonateController:reqRankInfo()
    local reqPara = {{"type",CCString:create("newexped_score_rank")}, 
                     {"group",CCString:create("local")}, 
                     {"selfId",CCString:create(utils.getSelfUid())}}
    utils.requestServer( 'nrank.info', reqPara, nil, function ( tbl )
            -- dump(tbl,"nrank.info------newexped_score_rank")
            gNotifierCenter:trigger("ExpeditionDonateRank_refresh", tbl)
    end ,nil)
end

function ExpeditionDonateController:refreshMainView(tbl)
    self.sumScore = atoi(tbl.sumScore)
    self.level = atoi(tbl.level)
    self.donationScore = atoi(tbl.donationScore)
    CCSafeNotificationCenter:postNotification("ExpeditionDonate_refresh")
end

function ExpeditionDonateController:getDonateBuffConfig()
    self.donateBuffConfig = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("newexped_donation")
    if xmlData then
        for k, v in pairs(xmlData) do
            table.insert(self.donateBuffConfig, v)
        end

        table.sort(self.donateBuffConfig, function (a, b)
            return atoi(a.level) < atoi(b.level)
        end)
    end
end

function ExpeditionDonateController:getDonateItemConfig()
    self.donateItemConfig = {}
    local stage = FortressController.getInstance():getCurStage()
    local donation = CCCommonUtilsForLua:call("getParamByGroupAndKey", "new_wk_reward", "stage", tostring(stage), "donation")
    local donationTbl = string.split(donation, "|")
    for k, v in ipairs(donationTbl) do
        local valueTbl = string.split(v, ";")
        self.donateItemConfig[valueTbl[1]] = atoi(valueTbl[2])
    end
    return self.donateItemConfig
end

return ExpeditionDonateController
