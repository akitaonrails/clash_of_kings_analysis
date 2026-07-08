-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 转盘管理类

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019BasinMgr")
local NewKpiFestivalThreeBasinMgr = class("NewKpiFestivalThreeBasinMgr",superClass)

local shopId = "127"
local _instance = nil
function NewKpiFestivalThreeBasinMgr.getInstance()
    if _instance == nil then
        _instance = NewKpiFestivalThreeBasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewKpiFestivalThreeBasinMgr:isOpen(  )
    return require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():isOpen()
end

function NewKpiFestivalThreeBasinMgr:getLocalXmlGroupName(  )
    return "discount_gamble_new"
end

function NewKpiFestivalThreeBasinMgr:requestBowlInfo(  )
    utils.requestServer("mall.data2",
    {{"mallId", CCString:create(shopId)}, },nil,function ( tbl )
        self.m_curData = tbl
    end)
end

function NewKpiFestivalThreeBasinMgr:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    utils.requestServer("mall.reward",
    {{"mallId", CCString:create(shopId)},
    {"num",CCInteger:create(prayTimes)},
    {"useFree",CCBool:create(isFree)}},nil,function ( tbl )
        tbl.m_prayFrom = from
        self:mergeItemAndSkill(tbl)
        self:refreshData(tbl)
        self.m_onBowlPrayEvent:emit(tbl)
    end)
end

function NewKpiFestivalThreeBasinMgr:reqLuckDrawByAd( adType )
    if adType == AD_TYPE.FESTIVAL_DRAW then
        utils.requestServer("mall.reward",
        {{"mallId", CCString:create(shopId)},
        {"num",CCInteger:create(1)},
        {"useFree",CCBool:create(true)},
        {"videoType",CCInteger:create(adType)}},nil,function ( tbl )
            tbl.m_prayFrom = "nafu"
            self:mergeItemAndSkill(tbl)
            self:refreshData(tbl)
            self.m_onBowlPrayEvent:emit(tbl)
            require("game.controller.LuaAdController").getInstance():setData(tbl)
        end)
    end
end

function NewKpiFestivalThreeBasinMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("mall.openBox",
        {{"mallId", CCString:create(shopId)}, 
        {"boxIndex",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            if tbl.infoDic and tbl.infoDic.boxIndex then
                self.m_curData = self.m_curData or {}
                if string.isNilOrEmpty(self.m_curData.processBoxStr) then
                    self.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
                else
                    self.m_curData.processBoxStr = string.format("%s;%s",self.m_curData.processBoxStr,tbl.infoDic.boxIndex)
                end
            end
            createTableFlyReward(tbl.rewardArray)
        end)
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

return NewKpiFestivalThreeBasinMgr