---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报 列表视图Cell类
---------------------------------------------------------------------------------------------
local PveBattleReportCell = class("PveBattleReportCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.m_ctrl = PveReportMgr.getInstance()
    self.ui.m_selectBtn:setSwallowsTouches(false)
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.pveReportMgr:getBattleReportCommod()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveBattleReportCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_itemNode:removeAllChildren()
    local isWin = info.win == '1'
    self.ui.m_loseSpr:setVisible(not isWin)
    self.ui.m_winSpr:setVisible(isWin)
    self.ui.m_redDot:setVisible(info.status == "0")
    self.ui.m_massAttackSpr:setVisible(info.type == '2')
    local resultTxt = isWin and getLang("52630090") or getLang("52630091")
    if info.type == '2' then
        -- 52630452=集结
        resultTxt = string.join('', resultTxt, '(', getLang('52630452'), ')')
    end
    self.ui.m_resultTxtDes:setString(resultTxt)
    local txtColor = isWin and cc.c3b(249,255,97) or cc.c3b(157,157,157)
    self.ui.m_resultTxtDes:setColor(txtColor)
    self.ui.m_dayTxt:setString(string.lstrip(os.date("!%m-%d", ( atoi(info.cTime) / 1000 )),'0'))
    local monsterData = self.m_query:getMonsterConfig(info.defUid)
    local monsterIds = string.split(monsterData.monster_team,';')
    local monsterName = self.m_query:getTeamNameWithData(monsterData)
    local desTxt = monsterData.monster_team and string.join('', monsterName, ' Lv.', monsterData.level_show) or monsterName
    self.ui.m_reportDes:setString(desTxt)
    local monsterPic = self.m_query:getMonsterIcon(monsterIds[1])
    local spr = utils.getSafeSprite(monsterPic, monsterPic)
    spr:setScale(0.6)
    self.ui.m_itemNode:addChild(spr)
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 选中按钮点击
---------------------------------------------------------------------------------------------
function PveBattleReportCell:onClickSelect()
    self.m_ctrl:showBattleReportDetailView(self.m_info.mailId)
end
return PveBattleReportCell
