<!--
 * @Description: 骑士系统文档
 * @Author: HanXiaoQiang
 * @Date: 2020-09-10 15:28:18
 * @LastEditTime: 2020-09-11 14:47:25
 * @LastEditors: HanXiaoQiang
-->
<h1> 骑士系统简要文档</h1>

### 总览
- 主界面: `KnightActivityView`
- 二级积分面板: `KnightActivityScoreView`
- 控制类: `KnightActivityController`
- 常量数据: `KnightActConstData`
- 子系统控制类基类: `KnightActControllerTemplate`
- 前端配置表: `KnightActConstData.XMLConfig`

### 文件目录：
- answerActivity-答题
- massCamp      -超级营地
- task          -任务
- teamBattle    -3V3组队作战
- knightLevel   -骑士等级、授勋、成就
- mainView      -骑士活动入口、流程、骑士活动信息面板
- mall          -骑士积分商店
---

<h2>1.主界面</h2>

---
#### 骑士主界面分为三个子页面：

+ 骑士字活动入口
        `mainView/KnightDailyView.lua`
+ 骑士等级界面
        `knightLevel/KnightActLevelView`
+ 骑士等级排行榜界面
        `rank/KnightActRankView`
---

<h2>2.维护/添加新类型活动</h2>
    
>
+ 创建新的文件目录
+ 数据类继承KnightActControllerTemplate,重写`openMainView`，`parsePanelData`，`getScoreViewNode`三个接口；关于活动配置数据，尽量在前端表`knight_activity_sub`中解析取值
+ 根绝新活动类型扩展`KnightActConstData.ActType2File`，扩展`KnightDailyView`中`positionTbl`的内容

    简单看下基类中的逻辑，添加活动极其方便
---

<h2>3.组队作战流程</h2>

这里需要重点说一下
  
1. `PlayerItemNode.lua` --玩家头像, 在组队（type=1. ，匹配(2,3)，作战(4)，结算(5,6) 界面中都用到，都是在这个文件中实现的，不同的外观做了不同的类型;

2. `DynamicSoldierAni.lua` --战场上士兵模型,里面逻辑比较清除，如果要修改动画或者扩展动作请查看文件里BehaviorTreeNode;

3. `TeamBattleManager.lua` --战场逻辑管理类，逻辑较多，每个接口有简单的描述，这里大致说一下从头参与作战到结束作战的流程吧～

>1. `reqInviteTeamData、reqJoinTeam` --请求创建/加入小队
>2. `reqQuitTeam` --请求退出小队 or 踢人（如果是队长，里面会再请求结算队伍，其他人会收到服务器推送，离开组队界面)
>3. `reqBeginMatching` --请求开始匹配，服务器返回成功后会进入匹配界面
>4. `reqCancelMatch` --请求取消匹配，队长才有资格，队员只能请求退出小队（同步是服务器推送. 
>5. 匹配成功后服务器推送`"push.knight.arena.fight"`,由基类分发任务去执行，每轮战斗结果产生后都会推送，客户端去主动请求战斗结果，拿到结果后去解析执行动画和结果展示
>6. `parseFightData` --解析战斗结果
>7. 一些人员变化的同步都是服务器推送的，例如有人退出小队，退出匹配，交换位置等

*<u>注意！！！服务器那边是不分阵营下发的，客户端展示的时候我方在界面左侧，敌方在右侧，这部分是客户端在界面上做的数据交换，在界面里通过_isSelfAtt判断</u>*

---
#### 界面流程

0. `KnightTeamScoreViewNode ` --入口界面
1. `TeamInviteView          ` --组队界面
2. `TeamInvitePlayerListView` --邀请盟友/联系人界面
3. `TeamBattleMatchView     ` --匹配界面
4. `TeamBattleView          ` --战场界面
5. `TeamBattleResultView    ` --结算界面
6. `TeamBattleHistoryView   ` --本轮战斗历史界面



