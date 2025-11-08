//
//  ContentView.swift
//  Zipcode
//
//  Created by yonezawanatsuko on 2025/11/08.
//

import SwiftUI
import Alamofire

struct ZipCloudResponse: Codable{
    //String?:文字列が入っているかもしれないし、入っていない（＝nil）かもしれない
    let message: String?
    let results: [Address]?
    let status: Int
}
//Hashable:「この型の値が、他の値と区別できるように一意な“印（ハッシュ値）”を持てる」ようにするためのプロトコル
struct Address: Codable,Hashable{
    let address1: String
    let address2: String
    let address3: String
    let kana1: String
    let kana2: String
    let kana3: String
    let prefcode: String
    let zipcode: String
    
    func address() -> String{
        return address1+address2+address3
    }
    func kana() -> String{
        return kana1+kana2+kana3
    }
}


struct ContentView: View {
    
    @StateObject var vm = ZipcodeViewModel()
    @FocusState var isFocused: Bool //キーボードのフォーカスを管理（閉じるため）
    let sampleArray: [String] = ["桃太郎", "🍡", "🐒", "🦆", "🐕", "おじいさん", "おばあさん", "鬼"]
//    let baseUrlStr = "https://zipcloud.ibsnet.co.jp/api/search"
//    @State var results: [Address] = []//検索結果を入れる配列
//    @State private var searchText = ""//テキストフィールドに入力した値を入れておく変数
    
    var body: some View {
        VStack {
            
            TextField("検索したい郵便番号を入力", text: $vm.searchText)
                .padding(8)// テキストフィールドの上下左右に8ずつ余白
                .border(.gray,width:3)// 上の.padding(8)のまわりに枠線
                .padding()// 枠線よりも外側に更に余白
                .keyboardType(.numberPad)
                .focused($isFocused)
                .toolbar{
                    ToolbarItemGroup(placement:.keyboard){
                        Spacer()
                        Button{
                            vm.requestAddressFromZipCloud(zipcode: vm.searchText)
                            isFocused = false
                        }label:{
                            Text("\(Image(systemName:"magnifyingglass"))検索")
                                .foregroundStyle(.tint)
                        }
                        .alert("エラー！",isPresented: $vm.isPresented) {
                            Button("OK", role:.cancel){
                                vm.isEmpty = false //検索結果の住所の有無を初期化
                            }
                        }message:{
                            if vm.isEmpty{
                                //郵便番号が存在しなかったとき
                                Text("存在しない番号です。")
                            }else{
                                //入力が数字7文字でなかったとき
                                Text("数字を７文字入力してください")
                            }
                        }
                    }
                }
            
            List{
                ForEach(vm.results,id:\.self){result in
                    Text(result.address()+"\n"+result.kana())
                }
            }
        }
        .padding()
        .onTapGesture {
            isFocused = false
        }
    }
//    //リクエスト送信用のメソッド
//    func requestAddressFromZipCloud(zipcode: String){
//        //リクエストに含ませるパラメータを用意(中身は検索する郵便番号)
//        let parameters: [String: Any] = ["zipcode": zipcode]
//        
//        //Alamofireを使ってリクエストを送信
//        AF.request(
//            baseUrlStr,    //アクセスするURL,リクエストを送るためのURLの共通部分
//            method: .get,  //GETリクエスト（情報を取りに行く）,HTTPメソッドを指定(GETの場合は省略可能)
//            parameters: parameters  //リクエストに含ませるパラメータ
//        )
//        //返ってきたJSON（生データ）をZipCloudResponse という構造体に変換してくれる
//        .responseDecodable(of: ZipCloudResponse.self) { response in
//            //返ってきたレスポンス(response)を場合分けして処理.
//            //ここでのresultはモディファイアの中で定義されているものなので自分で変数は作ってない。
//            switch response.result {
//            //通信成功時、value の中にレスポンスデータが入ってる！
//            case .success(let value):
//                //レスポンスに住所が無いときはreturnで処理を抜ける
//                //結果があれば、それを self.results に代入。なければ処理を抜ける。
//                guard let results = value.results else {
//                    print("No Address")
//                    return
//                }
//                self.results = results
//                
//            // 通信失敗時
//            //通信に失敗したらエラーを表示
//            case .failure(let error):
//                print(error)
//            }
//        }
//    }
//    
//    func isZipcode(enteredText:String) -> Bool{
//        //先頭から末尾まで、数字が7桁ちょうどの文字列
//        let pattern = "^[0-9]{7}$"
//        guard let regex = try? NSRegularExpression(pattern: pattern)else{
//            return false
//        }
//        let matches = regex.matches(in:enteredText,range:NSRange(location: 0, length: enteredText.count))
//        return matches.count == 1 ? true:false
//    }
    
}

#Preview {
    ContentView()
}
