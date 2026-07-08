-- 新海域捐献控制类
local SeaWarDonateController = class("SeaWarDonateController")
local _SeaWarDonateController_ = _SeaWarDonateController_ or nil

function SeaWarDonateController.getInstance()
    if not _SeaWarDonateController_ then
        _SeaWarDonateController_ = SeaWarDonateController.new()
    end
    return _SeaWarDonateController_
end

function SeaWarDonateController:ctor()
    self.donateItemConfig = {}
    self.normalNoDonateItem = {}
    self.lscore = 0
    self.hscore = 0
    self.lnum = 0
    self.hnum = 0
    self.clnum = 0
    self.chnum = 0
    self.rewardConfig = {}
    self.nowTabItemConfig = {}
    self.nowTabBaseNum = 1
    self.donateItems = {}
end

function SeaWarDonateController:purge()
    self.donateItemConfig = nil
    self.normalNoDonateItem = nil
    self.lscore = nil
    self.hscore = nil
    self.lnum = nil
    self.hnum = nil
    self.rewardConfig = nil
    self.clnum = nil
    self.chnum = nil
    self.nowTabItemConfig = nil
    self.nowTabBaseNum = nil
    self.donateItems = nil
end

function SeaWarDonateController:reqInfo()
    utils.requestServer( 'seeAreaContribute.contribute_info', nil, nil, function ( tbl )
            -- dump(tbl,"seeAreaContribute.contribute_info------")
            self:refreshMainView(tbl)
    end ,nil)
end

function SeaWarDonateController:reqDonateReward(index)
    local reqPara = {{"index", CCInteger:create(index)}}
    utils.requestServer( 'seeAreaContribute.contribute_award', reqPara, nil, function ( tbl )
            -- dump(tbl,"seeAreaContribute.contribute_award------")
            createTableFlyReward(tbl.reward)
    end ,nil)
end

function SeaWarDonateController:reqDonate(donateItem, type)
    local reqPara = {{"donateItem", CCString:create(donateItem)},
                    {"type", CCString:create(type)}}
    utils.requestServer( 'seeAreaContribute.contribute_item', reqPara, nil, function ( tbl )
            -- dump(tbl,"seeAreaContribute.donationItem------")
            self:reqInfo()
            --提示捐献成功
            LuaController:flyHint("", "", getLang("164116")) 
            
    end ,true)
end

function SeaWarDonateController:refreshMainView(tbl)
    self.lscore = atoi(tbl.lscore)
    self.hscore = atoi(tbl.hscore)
    self.lnum = atoi(tbl.lnum)
    self.hnum = atoi(tbl.hnum)
    self.clnum = atoi(tbl.clnum)
    self.chnum = atoi(tbl.chnum)
    self:getNomarlNoDonateItem(tbl)
    self:getDonateItemConfig(tbl.hItoN)
    self:updateRewardConfigData(tbl)
    
    CCSafeNotificationCenter:postNotification("SeaWarDonate_refresh")
end

function SeaWarDonateController:getNomarlNoDonateItem(tbl)
    self.normalNoDonateItem = {}
    if not string.isNilOrEmpty(tbl.noCanItem) then
        local strTbl = string.split(tbl.noCanItem, ";")
        for k, v in ipairs(strTbl) do
            self.normalNoDonateItem [v] = 1
        end
    end
end

function SeaWarDonateController:getDonateItemConfig(hItoN)
    self.donateItemConfig = {}
    if not string.isNilOrEmpty(hItoN) then
        local donationTbl = string.split(hItoN, ";")
        for k, v in ipairs(donationTbl) do
            local valueTbl = string.split(v, ":")
            self.donateItemConfig[valueTbl[1]] = atoi(valueTbl[2])
            self.normalNoDonateItem [valueTbl[1]] = 1
        end
    end
    return self.donateItemConfig
end

function SeaWarDonateController:updateRewardConfigData(tbl)
    if tbl then
        self.rewardConfig = {}
        local bottom = 0
        local curScore = self.lnum + self.hnum
        if not string.isNilOrEmpty(tbl.rewardConfig) then
            local configTbl = string.split(tbl.rewardConfig, "|") 
            for k, v in ipairs(configTbl) do
                local strTbl = string.split(v, ";") 
                local tmp = {
                    id = strTbl[1],
                    target = atoi(strTbl[2]),
                    reward = strTbl[3],
                    curPro = curScore,

                }
                table.insert(self.rewardConfig, tmp)
            end
        end

        for k, v in ipairs(self.rewardConfig) do
            v.bottom = bottom
            bottom = atoi(v.target)
            v.state = v.curPro >= v.target and "2" or "0"
            v.getRewardFunc = function() 
                                self:reqDonateReward(atoi(v.id))
                            end
            
            for _, value in ipairs(tbl.task or {}) do
                if v.id == value.id then
                    if value.state == "2" then
                        v.state = "1"
                    end
                    break
                end
            end
        end
    end
end

function SeaWarDonateController:setNowTabDonateItemConfig(itemConfig, baseNum)
    self.nowTabItemConfig = itemConfig
    self.nowTabBaseNum = baseNum
end

function SeaWarDonateController:setDonateItems(donateItems)
    self.donateItems = donateItems
end

return SeaWarDonateController
