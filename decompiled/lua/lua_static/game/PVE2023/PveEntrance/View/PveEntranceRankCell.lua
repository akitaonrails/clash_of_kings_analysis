---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 报名排行榜Cell
---------------------------------------------------------------------------------------------
local PveEntranceRankCell = class("PveEntranceRankCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceRankCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceRankCell.ccbi",0,viewSize,true,{
        'onMoreButtonClick'
    })
    self.ui.m_moreButton:setSwallowsTouches(false)
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEntranceRankCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    local data = self.m_query:getData()
    local rank = atoi(info.rank)
    if info.isMorCell then
        local curPageIdx = info.parentViewIns.m_rankCurPage + 1
        local maxPageIdx = self.m_query:getRankTotalPageNum()
        if idx == 0 then
            self.ui.m_moreTxt:setString(getLang('138130'))
            self.ui.m_moreButton:setEnabled(false)
        elseif curPageIdx >= maxPageIdx then
            self.ui.m_moreTxt:setString(getLang('660027'))
            self.ui.m_moreButton:setEnabled(false)
        else
            self.ui.m_moreTxt:setString(getLang('221126'))
            self.ui.m_moreButton:setEnabled(true)
        end
        self.ui.m_rootNode:setVisible(false)
        self.ui.m_moreRoot:setVisible(true)
    else
        self.ui.m_rootNode:setVisible(true)
        self.ui.m_moreRoot:setVisible(false)
        self.ui.m_sprBG1:setVisible(false)
        self.ui.m_sprBG2:setVisible(false)
        self.ui.m_sprBG3:setVisible(false)
        self.ui.m_sprBG4:setVisible(false)
        self.ui.m_numText:setVisible(false)
        self.ui.m_numspr1:setVisible(false)
        self.ui.m_numspr2:setVisible(false)
        self.ui.m_numspr3:setVisible(false)
        self.ui.m_selfheadSpr:setVisible(rank == self.m_query:getMyRankData())
        if rank == 1 then
            self.ui.m_sprBG1:setVisible(true)
            self.ui.m_numspr1:setVisible(true)
        elseif rank == 2 then
            self.ui.m_sprBG2:setVisible(true)
            self.ui.m_numspr2:setVisible(true)
        elseif rank == 3 then
            self.ui.m_sprBG3:setVisible(true)
            self.ui.m_numspr3:setVisible(true)
        else
            self.ui.m_numText:setVisible(true)    
            self.ui.m_numText:setString(info.rank)
        end

        local u_info = info.u_info
        self:setPlayerHeadIcon(u_info)
        local allname 
        local name = ""
        if not string.isNilOrEmpty(u_info.allianceName) then
            allname =_lang_1("108596", u_info.allianceName)
            name = "(" .. u_info.abbr .. ")" .. u_info.name
        elseif not string.isNilOrEmpty(u_info.abbr) then
            allname = ""
            name = "(" .. u_info.abbr .. ")" .. u_info.name
        else
            allname = ""
            name = u_info.name
        end
        self.ui.m_text2:setString(allname)
        self.ui.m_text1:setString(name)

        local curStatus = atoi(data.status)
        if curStatus == PveStage.WAITING_STAGE then
            self.ui.m_text3:setString(CC_CMDITOAL(info.score))
        elseif self.m_query:getRankLimitNum() > self.m_idx then
            local cellTxt = info.join == '1' and getLang('4510388') or getLang('4510387')
            local cellColor = info.join == '1' and cc.c3b(255,255,255) or cc.c3b(222,49,49)
            self.ui.m_text3:setString(cellTxt)
            self.ui.m_text3:setColor(cellColor)
        end
    end
end
---------------------------------------------------------------------------------------------
-- setPlayerHeadIcon -- 设置玩家头像
---------------------------------------------------------------------------------------------
function PveEntranceRankCell:setPlayerHeadIcon(u_info)
    local pic = u_info and u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    self.ui.m_headNode:removeAllChildren()
    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.45)
    self.ui.m_headNode:addChild(head)
    local picVer = tonumber(u_info and u_info.picVer or 0)
    local uid = u_info.uid
    local picfraId = u_info and u_info.picfraId
    picfraId = picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, picfraId, picVer, 60)
    self.ui.m_headNode:addChild(headIcon)
end
---------------------------------------------------------------------------------------------
-- onMoreButtonClick -- 点击获取更多
---------------------------------------------------------------------------------------------
function PveEntranceRankCell:onMoreButtonClick()
    if self.m_info.isMorCell then
        self.ui.m_moreButton:setEnabled(false)
        self.m_info.parentViewIns:getRankPageData()
    end
end
return PveEntranceRankCell

